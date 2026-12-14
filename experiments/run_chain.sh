#!/usr/bin/env bash
# Run several rounds one after another inside a tmux session, so they survive SSH disconnects.
#
#   bash experiments/run_chain.sh r1_baseline r2_evalaligned
#
# Watch:   tmux attach -t group7          (detach again with Ctrl+B, then D)
#          tail -f experiments/results/*/progress.log
# A round that fails stops the chain; fix it, then re-run the same command (finished steps are skipped).
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SESSION="${SESSION:-group7}"
[ $# -ge 1 ] || { echo "usage: run_chain.sh <round> [<round> ...]" >&2; exit 1; }
for r in "$@"; do [ -f "${ROOT}/experiments/rounds/${r}.env" ] || { echo "missing experiments/rounds/${r}.env" >&2; exit 1; }; done

CMD="cd '${ROOT}'"
for r in "$@"; do CMD+=" && bash experiments/run_round.sh ${r}"; done
CMD+="; echo \"chain finished with exit code \$?\" | tee experiments/results/chain_status_${SESSION}.txt; exec bash"

mkdir -p "${ROOT}/experiments/results"
rm -f "${ROOT}/experiments/results/chain_status_${SESSION}.txt"
if tmux has-session -t "${SESSION}" 2>/dev/null; then
    echo "tmux session '${SESSION}' already exists; attach with: tmux attach -t ${SESSION}" >&2
    exit 1
fi
tmux new-session -d -s "${SESSION}" "${CMD}"
echo "Started rounds [$*] in tmux session '${SESSION}'."
echo "Watch: tmux attach -t ${SESSION}   or   tail -f experiments/results/*/progress.log"
