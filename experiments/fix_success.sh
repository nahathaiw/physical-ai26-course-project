#!/usr/bin/env bash
# Recompute success_rate.txt / summary.md of finished rounds (parser bug before 11:10 on 2026-12-15:
# rollout.py writes "status": "succeeded", the old parser counted "success" -> always 0).
cd "$(dirname "$0")/.."
for r in "$@"; do
    O="experiments/results/$r"; [ -f "$O/rollout.jsonl" ] || continue
    NEW=$(python3 - "$O/rollout.jsonl" <<'PY'
import json, sys
eps = [json.loads(l) for l in open(sys.argv[1]) if '"episode"' in l]
eps = [e for e in eps if e.get("type") == "episode"]
ok = sum(e.get("status") in ("succeeded", "success") for e in eps)
print(f"success {ok}/{len(eps)} = {100*ok/max(len(eps),1):.1f}%")
PY
)
    OLD=$(cat "$O/success_rate.txt" 2>/dev/null)
    [ "$OLD" = "$NEW" ] && continue
    echo "$NEW" > "$O/success_rate.txt"
    [ -f "$O/summary.md" ] && sed -i "s|\*\*${OLD}\*\*|**${NEW}**|" "$O/summary.md"
    echo "[$(date '+%F %T')] [$r] corrected rollout result (parser fix): ${NEW} (was: ${OLD})" | tee -a "$O/progress.log"
done
