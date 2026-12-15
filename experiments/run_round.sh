#!/usr/bin/env bash
# Group 7 experiment harness: run one full round of the course loop for Toy Blocks Collection.
#
#   record (state machine) -> upload dataset -> ingest + verify -> train -> rollout -> compare -> summary
#
# Usage:   bash experiments/run_round.sh <round_name>
# Config:  experiments/rounds/<round_name>.env   (see experiments/README.md)
# Output:  experiments/results/<round_name>/      (logs, reports, summary.md)
#
# Every finished step leaves a marker in experiments/results/<round>/.done/, so re-running the
# same command resumes after the last finished step. Delete a marker to redo that step.
set -euo pipefail

ROUND="${1:?usage: run_round.sh <round_name>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"

CFG="experiments/rounds/${ROUND}.env"
[ -f "${CFG}" ] || { echo "No round config ${CFG}" >&2; exit 1; }

# ---- defaults (a round config overrides any of these) -----------------------------------------
HF_USER="${HF_USER:-Nahathaiwong}"
TASK="HCIS-ToyBlocksCollection-SingleArm-v0"
EVAL_FILE="eval/toy_blocks_collection_eval.py"
RECORD_CFG=""            # JSON for TOYBLOCKS_RECORD_CFG; empty = course defaults
DATASET=""               # dataset repo name; empty = toy_blocks_<round>
REUSE_DATASET=""         # name of an existing local dataset to train on instead of recording
NUM_DEMOS=100            # state-machine attempts (only successful ones are saved)
RECORD_NUM_ENVS=1        # parallel environments while recording
RECORD_SEED=1
SPECS="my_specs/object_pose.ttl my_specs/image_augmentation.ttl"
POLICY_TYPE="act"
POLICY_ARGS="--policy.chunk_size=100 --policy.n_action_steps=100"
TRAIN_STEPS=80000
SAVE_FREQ=20000
BATCH_SIZE=8
EVAL_ROUNDS=50
EVAL_NUM_ENVS=5
EVAL_SEED=42
SIM_VENV_PATH="${ROOT}/.venv-sim6"
UPLOAD=1                 # 1 = push dataset + policy to the Hugging Face Hub
RECORD_ONLY=0            # 1 = stop after recording + upload + verify (e.g. a top-up dataset)
SKIP_VERIFY=0            # 1 = skip ingest/verify (e.g. same dataset already verified by another round)
WAIT_FOR=""              # "<round>:<step> ..." to wait for first, e.g. "r2_evalaligned:record"
MERGE_FROM=""            # "<dataset> <dataset> ...": build this round's dataset by merging local datasets (no recording)
POLICY_FROM=""           # "<round>": evaluate that round's trained checkpoint instead of training
ACTION_HORIZON=""        # rollout --policy_action_horizon (actions run per policy inference); empty = trained value
# shellcheck disable=SC1090
source "${CFG}"
# Fallback overrides (set by supervise.sh after a failure): fewer parallel envs, run alone.
RECORD_NUM_ENVS="${FALLBACK_RECORD_NUM_ENVS:-${RECORD_NUM_ENVS}}"
EVAL_NUM_ENVS="${FALLBACK_EVAL_NUM_ENVS:-${EVAL_NUM_ENVS}}"
SERIAL="${SERIAL:-0}"     # 1 = heavy steps run alone (exclusive GPU lock); 0 = may run in parallel
DATASET="${DATASET:-toy_blocks_${ROUND}}"
DATA_NAME="${REUSE_DATASET:-${DATASET}}"
DATA_DIR="datasets/${HF_USER}/${DATA_NAME}"
JOB="${ROUND}_${POLICY_TYPE}"
TRAIN_DIR="outputs/train/${JOB}"
CKPT="${TRAIN_DIR}/checkpoints/last/pretrained_model"
[ -n "${POLICY_FROM}" ] && CKPT="outputs/train/${POLICY_FROM}_${POLICY_TYPE}/checkpoints/last/pretrained_model"
OUT="experiments/results/${ROUND}"
STORE="stores/${DATA_NAME}"
mkdir -p "${OUT}/.done"

# One runner per round at a time: a second invocation waits here, then skips finished steps.
exec 9>"${OUT}/.lock"
if ! flock -n 9; then
    echo "[$(date '+%F %T')] [${ROUND}] another runner holds the lock; waiting" | tee -a "${OUT}/progress.log"
    flock 9
fi

GLOCK="experiments/results/.heavy.lock"
exec 8>"${GLOCK}"
heavy_begin() {
    if [ "${SERIAL}" = 1 ]; then
        log "$1: waiting to run alone (SERIAL=1)"; flock -x 8
    else
        flock -s 8
    fi
}
heavy_end() { flock -u 8; }
log() { echo "[$(date '+%F %T')] [${ROUND}] $*" | tee -a "${OUT}/progress.log"; }
done_step() { [ -f "${OUT}/.done/$1" ]; }
mark() { date '+%F %T' > "${OUT}/.done/$1"; }

# Clean environment: no conda, no leaked virtualenv.
CLEAN_PATH="$(echo "${PATH}" | tr ':' '\n' | grep -v -e conda -e '/\.venv' | paste -sd:)"
CLEAN_PATH="${HOME}/.local/bin:${CLEAN_PATH}"
clean_env() { env -u CONDA_PREFIX -u CONDA_DEFAULT_ENV -u CONDA_SHLVL -u CONDA_PROMPT_MODIFIER \
    -u CONDA_EXE -u CONDA_PYTHON_EXE -u PYTHONPATH -u VIRTUAL_ENV -u LD_LIBRARY_PATH \
    PATH="${CLEAN_PATH}" HF_USER="${HF_USER}" "$@"; }
# Simulator shell (Isaac Sim) and general shell (training / verification).
sim() { clean_env PYTHONUNBUFFERED=1 SIM_VENV="${SIM_VENV_PATH}" bash -c "source scripts/sim_env.sh >/dev/null && $*"; }
gen() { clean_env PYTHONUNBUFFERED=1 PATH="${ROOT}/.venv/bin:${CLEAN_PATH}" bash -c "$*"; }

for W in ${WAIT_FOR}; do
    W_MARK="experiments/results/${W%%:*}/.done/${W##*:}"
    if [ ! -f "${W_MARK}" ]; then
        echo "[$(date '+%F %T')] [${ROUND}] waiting for ${W}" | tee -a "${OUT}/progress.log"
        while [ ! -f "${W_MARK}" ]; do sleep 60; done
    fi
done

cp "${CFG}" "${OUT}/round.env"
[ -n "${RECORD_CFG}" ] && cp "${RECORD_CFG}" "${OUT}/record_cfg.json"
log "start: dataset=${DATA_NAME} policy=${POLICY_TYPE} steps=${TRAIN_STEPS} git=$(git rev-parse --short HEAD)$(git diff --quiet || echo '+dirty')"

# ---- 1. record ---------------------------------------------------------------------------------
if [ -n "${REUSE_DATASET}" ]; then
    log "record: skipped, reusing ${DATA_DIR}"
elif [ -n "${MERGE_FROM}" ] && ! done_step record; then
    log "record: merging ${MERGE_FROM} -> ${DATASET} (no new recording)"
    rm -rf "${DATA_DIR}"
    gen "python - ${MERGE_FROM} <<'EOF'
import sys
from lerobot.datasets.lerobot_dataset import LeRobotDataset
from lerobot.datasets.dataset_tools import merge_datasets
srcs = [LeRobotDataset('${HF_USER}/' + n, root='datasets/${HF_USER}/' + n) for n in sys.argv[1:]]
for n, d in zip(sys.argv[1:], srcs):
    print(f'{n}: {d.num_episodes} episodes')
m = merge_datasets(srcs, output_repo_id='${HF_USER}/${DATASET}', output_dir='${DATA_DIR}')
print(f'merged: {m.meta.total_episodes} episodes, {m.meta.total_frames} frames')
EOF" > "${OUT}/record.log" 2>&1
    tail -n 1 "${OUT}/record.log" | tee -a "${OUT}/progress.log"
    mark record
elif ! done_step record; then
    log "record: ${NUM_DEMOS} attempts, ${RECORD_NUM_ENVS} env(s), seed ${RECORD_SEED}, cfg=${RECORD_CFG:-course defaults}"
    RESUME=""
    if [ -d "${DATA_DIR}" ]; then
        if gen "python -c \"from lerobot.datasets.lerobot_dataset import LeRobotDataset as D; D('${HF_USER}/${DATASET}', root='${DATA_DIR}')\"" >/dev/null 2>&1; then
            RESUME="--resume"; log "record: resuming existing dataset ${DATA_DIR}"
        else
            BROKEN="${DATA_DIR}_broken_$(date +%H%M%S)"; mv "${DATA_DIR}" "${BROKEN}"
            log "record: existing dataset could not be loaded (crash?); moved to ${BROKEN}, recording fresh"
        fi
    fi
    heavy_begin record
    REC_ENV=""
    [ -n "${RECORD_CFG}" ] && REC_ENV="TOYBLOCKS_RECORD_CFG=${ROOT}/${RECORD_CFG}"
    sim "${REC_ENV} python scripts/datagen/generate.py --task ${TASK} --num_demos ${NUM_DEMOS} \
        --num_envs ${RECORD_NUM_ENVS} --seed ${RECORD_SEED} --device cuda --enable_cameras --headless \
        --record --use_lerobot_recorder --lerobot_dataset_repo_id ${HF_USER}/${DATASET} ${RESUME}" \
        > "${OUT}/record.log" 2>&1
    heavy_end
    grep -a -E 'success\.|\[Data Usage\]' "${OUT}/record.log" | tail -1 | tee -a "${OUT}/progress.log" || true
    mark record
fi

# Dataset stats (also proves it loads).
gen "python - <<'EOF'
from lerobot.datasets.lerobot_dataset import LeRobotDataset
ds = LeRobotDataset('${HF_USER}/${DATA_NAME}', root='${DATA_DIR}')
print(f'episodes={ds.num_episodes} frames={ds.num_frames} fps={ds.fps} hours={ds.num_frames/ds.fps/3600:.2f}')
EOF" 2>/dev/null | tail -1 | tee "${OUT}/dataset_stats.txt" | sed 's/^/  dataset: /' | tee -a "${OUT}/progress.log"

# ---- 2. upload dataset -------------------------------------------------------------------------
if [ "${UPLOAD}" = 1 ] && [ -z "${REUSE_DATASET}" ] && ! done_step upload_dataset; then
    log "upload: dataset ${HF_USER}/${DATASET}"
    gen "hf upload ${HF_USER}/${DATASET} ${DATA_DIR} --repo-type dataset --private" > "${OUT}/upload_dataset.log" 2>&1
    tail -1 "${OUT}/upload_dataset.log" | tee -a "${OUT}/progress.log"
    mark upload_dataset
fi

# ---- 3. verify ---------------------------------------------------------------------------------
if [ "${SKIP_VERIFY}" = 1 ] && ! done_step verify; then
    log "verify: skipped (SKIP_VERIFY=1; dataset ${DATA_NAME} is verified by its own round)"
    echo "verify skipped: same dataset as round that recorded ${DATA_NAME}" > "${OUT}/verify.txt"
    mark verify
fi
if ! done_step verify; then
    log "verify: ${SPECS}"
    gen "uv run python scripts/store.py ingest --dataset ${DATA_DIR}" > "${OUT}/ingest.log" 2>&1
    gen "uv run python scripts/store.py verify --store ${STORE} --spec ${SPECS} --format text \
        --json ${OUT}/verify.json" > "${OUT}/verify.txt" 2>&1 || true   # exit 1 = coverage not met
    grep -E 'RESULT|VIOLATION|ERROR' "${OUT}/verify.txt" | head -8 | sed 's/^/  /' | tee -a "${OUT}/progress.log" || true
    rm -rf "${OUT}/figures_verify"; cp -r "${STORE}/figures" "${OUT}/figures_verify" 2>/dev/null || true
    mark verify
fi

if [ "${RECORD_ONLY}" = 1 ]; then
    { echo "# Round ${ROUND} (record only)"; echo; echo "- Finished: $(date '+%F %T')"; echo "- Dataset: ${HF_USER}/${DATA_NAME}: $(cat "${OUT}/dataset_stats.txt")";
      echo; echo '```'; grep -a -E 'Round done' "${OUT}/record.log"; echo '```'; echo; echo '```'; grep -E 'RESULT|VIOLATION|WARNING|ERROR' "${OUT}/verify.txt" | head -30; echo '```'; } > "${OUT}/summary.md"
    mark compare
    log "finished (record only): $(cat "${OUT}/dataset_stats.txt")"
    exit 0
fi

# ---- 4. train ----------------------------------------------------------------------------------
if [ -n "${POLICY_FROM}" ] && ! done_step train; then
    log "train: skipped, evaluating ${POLICY_FROM}'s checkpoint ${CKPT}"
    cp "experiments/results/${POLICY_FROM}/wandb_url.txt" "${OUT}/wandb_url.txt" 2>/dev/null || true
    mark train
fi
if ! done_step train; then
    log "train: ${POLICY_TYPE}, ${TRAIN_STEPS} steps, batch ${BATCH_SIZE}"
    # Never delete a finished training (lesson of 2026-12-15: a failed Hub push after 80k steps
    # made the retry wipe a 5-hour checkpoint). Only an unfinished run is started fresh.
    if [ -d "${CKPT}" ] && [ -f "${TRAIN_DIR}/.train_complete" ]; then
        log "train: found finished checkpoint ${CKPT}, keeping it"
    else
        rm -rf "${TRAIN_DIR}"
    fi
    heavy_begin train
    PUSH="--policy.push_to_hub=false"   # pushed separately below, so a network error can't fail training
    [ -f "${TRAIN_DIR}/.train_complete" ] || gen "lerobot-train --dataset.repo_id=${HF_USER}/${DATA_NAME} --dataset.root=${DATA_DIR} \
        --policy.type=${POLICY_TYPE} --policy.device=cuda ${POLICY_ARGS} ${PUSH} \
        --steps=${TRAIN_STEPS} --save_freq=${SAVE_FREQ} --batch_size=${BATCH_SIZE} \
        --output_dir=${TRAIN_DIR} --job_name=${JOB} \
        --wandb.enable=${WANDB:-true} --wandb.project=toy_blocks_group7" > "${OUT}/train.log" 2>&1 || true
    if [ -d "${CKPT}" ] && grep -a -q -E "${TRAIN_STEPS}/${TRAIN_STEPS}|End of training" "${OUT}/train.log"; then
        touch "${TRAIN_DIR}/.train_complete"
    fi
    if [ ! -f "${TRAIN_DIR}/.train_complete" ]; then heavy_end; log "train: FAILED (see train.log)"; exit 1; fi
    if [ "${UPLOAD}" = 1 ]; then
        for try in 1 2 3; do
            if gen "hf upload ${HF_USER}/${JOB} ${CKPT} --private" > "${OUT}/upload_policy.log" 2>&1; then
                log "upload: policy ${HF_USER}/${JOB}"; break
            fi
            log "upload: policy push failed (try ${try}), training is kept"; sleep 60
        done
    fi
    heavy_end
    grep -a -o 'https://wandb.ai/[^ ]*' "${OUT}/train.log" | head -1 > "${OUT}/wandb_url.txt" || true
    log "train: done, wandb $(cat "${OUT}/wandb_url.txt" 2>/dev/null)"
    mark train
fi

# ---- 5. rollout --------------------------------------------------------------------------------
if ! done_step rollout; then
    HZ=""; [ -n "${ACTION_HORIZON}" ] && HZ="--policy_action_horizon=${ACTION_HORIZON}"
    log "rollout: ${EVAL_ROUNDS} episodes, ${EVAL_NUM_ENVS} env(s), seed ${EVAL_SEED} ${HZ}"
    heavy_begin rollout
    sim "python scripts/rollout.py --task=${EVAL_FILE} --policy_type=lerobot-${POLICY_TYPE} \
        --policy_checkpoint_path=${CKPT} --device=cuda --enable_cameras --headless \
        --eval_rounds=${EVAL_ROUNDS} --num_envs=${EVAL_NUM_ENVS} --seed=${EVAL_SEED} ${HZ}" > "${OUT}/rollout.log" 2>&1
    heavy_end
    grep -a -o 'outputs/rollout/[0-9-]*\.jsonl' "${OUT}/rollout.log" | head -1 > "${OUT}/rollout_log_path.txt"
    cp "$(cat "${OUT}/rollout_log_path.txt")" "${OUT}/rollout.jsonl"
    mark rollout
fi
python3 - "${OUT}/rollout.jsonl" <<'EOF' | tee "${OUT}/success_rate.txt" | sed 's/^/  rollout: /' | tee -a "${OUT}/progress.log"
import json, sys
eps = [json.loads(l) for l in open(sys.argv[1]) if '"episode"' in l]
eps = [e for e in eps if e.get("type") == "episode"]
ok = sum(e.get("status") in ("succeeded", "success") for e in eps)
print(f"success {ok}/{len(eps)} = {100*ok/max(len(eps),1):.1f}%")
EOF

# ---- 6. compare --------------------------------------------------------------------------------
if ! done_step compare; then
    log "compare: rollout vs dataset coverage"
    gen "uv run python scripts/store.py compare --store ${STORE} --spec ${SPECS} \
        --rollout-log ${OUT}/rollout.jsonl --format text" > "${OUT}/compare.txt" 2>&1 || true
    rm -rf "${OUT}/figures_compare"; cp -r "${STORE}/figures/compare" "${OUT}/figures_compare" 2>/dev/null || true
    mark compare
fi

# ---- 7. summary --------------------------------------------------------------------------------
{
    echo "# Round ${ROUND}"
    echo
    echo "- Finished: $(date '+%F %T')"
    echo "- Git: $(git rev-parse --short HEAD)$(git diff --quiet || echo ' (uncommitted changes)'), branch $(git branch --show-current)"
    echo "- Record config: ${RECORD_CFG:-course defaults}$([ -n "${REUSE_DATASET}" ] && echo " (reused dataset ${REUSE_DATASET})")"
    echo "- Dataset: ${HF_USER}/${DATA_NAME}: $(cat "${OUT}/dataset_stats.txt")"
    echo "- Policy: ${POLICY_TYPE} ${POLICY_ARGS}, ${TRAIN_STEPS} steps, batch ${BATCH_SIZE}; checkpoint ${CKPT}"
    echo "- W&B: $(cat "${OUT}/wandb_url.txt" 2>/dev/null)"
    [ -n "${POLICY_FROM}" ] && echo "- Policy reused from round ${POLICY_FROM} (no training in this round)"
    echo "- Action horizon at rollout: ${ACTION_HORIZON:-as trained}"
    echo "- Rollout: ${EVAL_ROUNDS} episodes, seed ${EVAL_SEED}, ${EVAL_FILE}: **$(cat "${OUT}/success_rate.txt")**"
    echo
    echo "## Verification (dataset vs. spec)"
    echo '```'; grep -E 'RESULT|VIOLATION|WARNING|ERROR|episodes' "${OUT}/verify.txt" | head -30; echo '```'
    echo
    echo "## Compare (rollout vs. dataset coverage)"
    echo "Full report: compare.txt. Key lines per spec:"
    echo '```'; grep -E '^Spec |^Runs |covered: |success: |^In distribution|success .* in distribution|^RESULT|^COMBINED' "${OUT}/compare.txt"; echo '```'
} > "${OUT}/summary.md"
log "finished: $(cat "${OUT}/success_rate.txt"); summary ${OUT}/summary.md"
