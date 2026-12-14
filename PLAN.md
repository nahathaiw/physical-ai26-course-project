# Plan: Toy Blocks Collection (solo fallback track)

Owner: Nahathai (Group 7). Goal: **by 16:00 on 2026-12-15**, have a full, working pipeline and at least
two improvement rounds with before/after numbers, as a fallback the group can reuse or redo later.

Branch `try-isaacsim6` (local). Simulator: Isaac Sim 6.0 (`.venv-sim6`), because 5.1 crashes on this
RTX 5090 + driver 595. Training: `.venv` with PyTorch cu128. See `log.md` for every detail.

---

## The idea (what the report's "evaluation feedback" loop will show)

The course's default recording settings deliberately do **not** match the evaluation:

| | Recording defaults (`toy_blocks_collection_env_cfg.py`) | Evaluation (`eval/toy_blocks_collection_eval.py`) |
|---|---|---|
| green block start | (3.25, 0.95) ± 5 cm | (3.45, 0.82) ± 3 cm |
| blue block start | (3.40, 0.80) ± 5 cm | (3.33, 0.82) ± 3 cm |
| red block start | (3.50, 0.90) ± 5 cm | (3.39, 0.72) ± 3 cm |
| light intensity | 4500–5500 | 2500–8000 |
| color temperature | 5300–5900 K | 3000–6500 K |
| task wording (name / color) | 99% / 1% | 50% / 50% |

- **Round 1 (baseline)** records with the defaults. Verification against our specs (written to cover
  the evaluation conditions) should show coverage gaps, and compare should show the rollouts are
  out of distribution.
- **Round 2 (eval-aligned)** moves the recording randomization to cover the evaluation conditions
  (allowed by spec §5.4.3). Verification should pass, and the success rate should go up.
- **Later rounds** (if time allows) test one change at a time: more data, another policy
  (Diffusion), action horizon, and so on.

## Specs (`my_specs/`): proposal, the group can change them

| Axis | Spec | Rationale |
|---|---|---|
| Object Poses | Per block: the eval start area (center ± 3 cm), 3×3 grid (2 cm cells), ≥ 3 episodes per cell | Covers exactly where the evaluation places each block; 2 cm cells are finer than the block size, and 3 per cell = 27+ episodes per block |
| Image Augmentations (lighting) | Intensity 2500–8000, temperature 3000–6500 K, 3×3 bins, ≥ 3 per cell | The evaluation's full lighting range |
| Object Properties (wording) | Not checked yet | ACT ignores the task text; matters only for language policies (GR00T, SmolVLA) |

## Timeline (approximate)

| Time | Step | Status |
|---|---|---|
| 00:00–01:45 | Setup, fixes (Isaac Sim 6.0, PyTorch cu128, FFmpeg), end-to-end test | ✅ done |
| 01:45–02:30 | Specs, experiment harness, harness self-test (`r0_check`) | ⏳ |
| ~02:30–05:30 | **Round 1, baseline**: record 100 → verify → train ACT 80k → rollout 50 → compare | |
| ~05:30–08:30 | **Round 2, eval-aligned**: same pipeline with the eval-aligned recording config | |
| ~08:30–12:00 | **Round 3+**: one change at a time, chosen from the round 2 results | |
| ~12:00–15:00 | Meeting summary: tables, coverage figures, W&B curves, videos, decisions for the group | |
| 16:00 | Group meeting | |

## How to run (the harness)

```bash
bash experiments/run_round.sh <round_name>        # one round, resumable
bash experiments/run_chain.sh r1_baseline r2_evalaligned   # several rounds in a row, in tmux
```

- Round configs: `experiments/rounds/<name>.env`; recording overrides: `experiments/record_cfgs/*.json`
- Results per round: `experiments/results/<name>/summary.md` (+ logs, verify/compare reports, figures)
- Details: `experiments/README.md`

## Decision rules for the next round

1. Coverage not met → record more, or widen the randomization where cells are short.
2. Coverage met but low success → the model side: more training steps, another policy, action horizon.
3. Success is much lower *outside* coverage than inside → widen the data toward those regions.
4. Change **one thing per round**, so the before/after comparison means something.

## Not in scope tonight

- The report and presentation video (group work).
- Keyboard teleoperation (needs the Isaac Sim window; there's no desktop over SSH).
- Official numbers on Isaac Sim 5.1 (needs GlowsAI or the TAs' OK for 6.0).
