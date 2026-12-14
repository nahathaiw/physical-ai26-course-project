# Experiment harness (Group 7, Toy Blocks Collection)

One command runs a full round of the course loop:

```
record (state machine) → upload dataset → ingest + verify → train → rollout → compare → summary
```

```bash
bash experiments/run_round.sh r1_baseline                   # one round (resumable)
bash experiments/run_chain.sh r1_baseline r2_evalaligned    # several rounds, in tmux session "group7"
tail -f experiments/results/*/progress.log                   # watch progress
```

## Files

| Path | What |
|---|---|
| `run_round.sh` | Runs one round. Each finished step writes `results/<round>/.done/<step>`; re-running skips finished steps (delete a marker to redo a step). |
| `run_chain.sh` | Runs several rounds in a row inside tmux, so they keep going if SSH disconnects. |
| `rounds/<round>.env` | Round settings (bash variables). Anything not set uses the defaults at the top of `run_round.sh`. |
| `record_cfgs/*.json` | Recording randomization overrides, passed to the task config via `TOYBLOCKS_RECORD_CFG` (block start centers/ranges, light ranges, wording mix). Rollout never reads them. |
| `results/<round>/` | `summary.md`, `progress.log`, `record.log`, `verify.txt/json`, `train.log`, `rollout.log/jsonl`, `compare.txt`, figures. |

## Round settings (with defaults)

| Variable | Default | Meaning |
|---|---|---|
| `RECORD_CFG` | empty (course defaults) | JSON in `record_cfgs/` |
| `NUM_DEMOS` | 100 | State-machine attempts; only successes are saved |
| `RECORD_NUM_ENVS` | 1 | Parallel environments while recording |
| `RECORD_SEED` | 1 | Recording seed (use a different one per round) |
| `REUSE_DATASET` | empty | Train on an existing local dataset instead of recording (e.g. to compare policies on the same data) |
| `SPECS` | `my_specs/object_pose.ttl my_specs/image_augmentation.ttl` | Specs for verify/compare |
| `POLICY_TYPE` / `POLICY_ARGS` | `act` / chunk 100, 100 action steps | LeRobot policy |
| `TRAIN_STEPS` / `SAVE_FREQ` / `BATCH_SIZE` | 80000 / 20000 / 8 | Training |
| `EVAL_ROUNDS` / `EVAL_NUM_ENVS` / `EVAL_SEED` | 50 / 5 / 42 | Rollout; keep the seed fixed to compare rounds |
| `UPLOAD` | 1 | Push dataset and policy to the Hub (private repos) |
| `WANDB` | true | Log training to W&B project `toy_blocks_group7` |

## The recording override (`TOYBLOCKS_RECORD_CFG`)

Added to `packages/simulator/src/simulator/tasks/toy_blocks_collection/toy_blocks_collection_env_cfg.py`.
When the variable is unset, the task behaves exactly as shipped. Example (`record_cfgs/eval_aligned.json`):

```json
{
  "init_pos": {"green_block": [3.45, 0.82, 0.45], "blue_block": [3.33, 0.82, 0.45], "red_block": [3.39, 0.72, 0.45]},
  "pose_ranges": {"green_block": {"x": [-0.04, 0.04], "y": [-0.04, 0.04]}, "...": {}},
  "intensity_range": [2500.0, 8000.0],
  "color_temperature_range": [3000.0, 6500.0],
  "reference_weights": {"name": 0.5, "color": 0.5}
}
```

## Environment notes (this machine)

- Simulator: `.venv-sim6` (Isaac Sim 6.0, Python 3.12), via `SIM_VENV` + `scripts/sim_env.sh`. Isaac Sim 5.1 crashes on the RTX 5090 + driver 595.
- Training: `.venv`, with PyTorch 2.7.0 **cu128** (the default cu126 build has no RTX 50-series kernels).
- The scripts strip conda and stray virtualenvs from the environment before every step.

## Crash backup plan (`supervise.sh`)

Rounds run in parallel to use the GPU (several recordings/trainings at once). If a round's runner stops
before finishing (crash, out of memory, ...), `supervise.sh` retries it automatically, resuming after
the last finished step:

| Level | What changes |
|---|---|
| 1 | Same settings, but its heavy steps (record/train/rollout) run **alone**: `SERIAL=1` takes an exclusive lock, so no other heavy step runs at the same time |
| 2 | Alone + half the parallel envs (record 4, rollout 5) |
| 3 | Alone + one env at a time (record 1, rollout 1), the original slow-but-safe setup |

- A dataset left unloadable by a crash is moved to `<dataset>_broken_<time>` and recorded again from scratch.
- Parallel or serial only changes wall-clock time, not results: simulation steps are fixed (1/60 s), training uses the same steps/batch/data, and rollout episodes depend only on the seed and episode index.
- Log: `experiments/results/supervisor.log`. Start: `tmux new-session -d -s group7-supervisor "bash experiments/supervise.sh <rounds...>"`.
