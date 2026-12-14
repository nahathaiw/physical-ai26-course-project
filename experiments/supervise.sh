#!/usr/bin/env bash
# Backup plan for crashes: watch rounds and retry any that stop before finishing.
#
#   bash experiments/supervise.sh r1_baseline r2_evalaligned r3_evalaligned_diffusion
#   (normally started in tmux: SESSION=group7-supervisor ... see experiments/README.md)
#
# For each round: wait while a runner for it is active. If it then has no compare marker
# (= it stopped early), retry with fallback levels, each resuming after the last finished step:
#   level 1: same settings, but heavy steps run alone (SERIAL=1: no parallel recording/training/rollout)
#   level 2: alone + half the parallel envs (record 4, rollout 5)
#   level 3: alone + one env at a time (record 1, rollout 1), the original slow-but-safe setup
# Rounds are watched in parallel; the log is experiments/results/supervisor.log.
set -uo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "${ROOT}"
LOG="experiments/results/supervisor.log"
say() { echo "[$(date '+%F %T')] $*" | tee -a "${LOG}"; }

running() { pgrep -f "run_round.sh $1\$" >/dev/null || pgrep -f "run_round.sh $1 " >/dev/null; }
finished() { [ -f "experiments/results/$1/.done/compare" ] && [ -f "experiments/results/$1/summary.md" ]; }

watch_round() {
    local r="$1" level
    while true; do
        while running "${r}"; do sleep 60; done
        if finished "${r}"; then say "${r}: finished"; return 0; fi
        # Give a chain a moment to start the round (e.g. right after the previous round ended).
        sleep 90
        running "${r}" && continue
        finished "${r}" && { say "${r}: finished"; return 0; }
        say "${r}: stopped before finishing; starting fallback retries"
        for level in 1 2 3; do
            case "${level}" in
                1) envs=(SERIAL=1) ;;
                2) envs=(SERIAL=1 FALLBACK_RECORD_NUM_ENVS=4 FALLBACK_EVAL_NUM_ENVS=5) ;;
                3) envs=(SERIAL=1 FALLBACK_RECORD_NUM_ENVS=1 FALLBACK_EVAL_NUM_ENVS=1) ;;
            esac
            say "${r}: retry level ${level}: ${envs[*]}"
            if env "${envs[@]}" bash experiments/run_round.sh "${r}" >> "experiments/results/${r}/supervisor_retry.log" 2>&1; then
                say "${r}: finished on retry level ${level}"
                return 0
            fi
            say "${r}: retry level ${level} failed (see experiments/results/${r}/progress.log and supervisor_retry.log)"
        done
        say "${r}: GAVE UP after 3 fallback levels; needs a manual fix"
        return 1
    done
}

say "supervisor started for: $*"
for r in "$@"; do watch_round "${r}" & done
wait
say "supervisor done"
