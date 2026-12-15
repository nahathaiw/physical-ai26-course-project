# Group 7 — Toy Blocks Collection: overnight results (2026-12-15)

Solo fallback run by Nahathai (with Claude Code), 01:58–16:00, branch `try-isaacsim6`.
Full details: `log.md`; per round: `experiments/results/<round>/summary.md`.

## Headline

**Recording where the evaluation actually puts the blocks and lights took ACT from 0% to 68%.**

| Round | Policy | Training data | Eval success (50 eps, seed 42) |
|---|---|---|---|
| r1_baseline | ACT, 80k steps | 88 eps, course-default recording area/lighting | **0/50 = 0%** |
| r2_evalaligned | ACT, 80k steps | 73 eps, recorded in the eval's block areas + lighting | **34/50 = 68%** |
| r4_evalaligned_merged | ACT, 80k steps | 102 eps = r2 + 29-ep top-up (same settings) | 14/50 = 28% (re-test alone: 14/50 again) |
| r3_evalaligned_diffusion | Diffusion, 80k steps | same as r2 | 1/50 = 2% |
| r2_h50 | r2's ACT, re-plan every 50 actions (instead of 100) | — | 0/50 = 0% |
| r2_h25 | r2's ACT, re-plan every 25 actions | — | 0/40 so far (final ~15:10) |

W&B (project `toy_blocks_group7`): r1 `v8995i39`, r2 `9753brdg`, r3 `0r8h75j0`, r4 `wvr0v6q3`.
Datasets and policies are private on the HF Hub under `Nahathaiwong/`.

## Why: evaluation feedback (the course loop)

1. **Found the mismatch by reading the eval file.** The default recording config places the blocks
   ±5 cm around different centers than the eval (±3 cm), and the eval's lighting range is much wider
   (intensity 2500–8000 vs 4500–5500; color temperature 3000–6500 K vs 5300–5900 K).
2. **Wrote specs for the eval area** (`my_specs/object_pose.ttl`, `my_specs/image_augmentation.ttl`:
   3×3 cells per block and for lighting, ≥ 3 episodes per cell).
3. **Verification (store.py verify):**
   - r1 (defaults): both specs NOT met, dozens of empty cells.
   - r2: pose spec 5 cells short (edge cells), **lighting met**.
   - r4 (r2 + top-up): pose spec **3 cells short**, lighting met.
4. **Compare (rollout vs dataset coverage):**
   - r1: **0/50 eval runs inside its data's coverage** → 0/50 success. The policy never saw the eval's layouts.
   - r2: 24/50 runs in distribution. Success in vs. out was 13/24 vs. 21/26, so with ~25 runs per group the in/out split is noisy; the big effect is r1 vs r2.

## Other findings

- **Re-planning more often hurt a lot:** r2's model with `--policy_action_horizon=50` → 0/50, 25 → 0/40 so far (vs 34/50 at 100).
  Likely a re-plan mid-motion doesn't line up with the previous chunk. To check: watch a rollout video.
- **Diffusion Policy (same data as r2) got 1/50.** With 73 episodes and 80k steps (batch 8), Diffusion is far
  behind ACT (34/50). Diffusion usually needs more training/data; with our time budget, ACT is the policy to keep.
- **Rollouts are reproducible:** re-testing r4's checkpoint alone gave 14/50 again, with the same outcome on 46 of
  50 episodes. GPU load during testing doesn't change results, so the gaps between rounds are real.
- **More data was not automatically better:** r4 (102 eps) 28% vs r2 (73 eps) 68%. Not a merge bug (merged
  frames checked identical) and not test noise (see above). So it comes from training: a different dataset mix /
  fewer passes over each episode (same 80k steps), or plain ACT seed variance. Next: retrain r2 with another
  seed to measure the spread.
- **Scripted demo success:** 85% of attempts at default positions, 70% at eval positions (60% in the top-up).
  The eval area's edge cells are the hardest, and they're the ones still short in coverage.

## Engineering problems solved (worth telling the TAs)

- Isaac Sim 5.1 segfaults on RTX 5090 + driver 595 → Isaac Sim 6.0 (separate venv) works.
- PyTorch cu126 has no RTX 50 kernels → cu128 build.
- torchcodec needed FFmpeg 7 → preloaded inside the training venv only.
- `generate.py` with `--num_envs > 1`: one dropped block aborted all parallel envs → fixed per env.
- GPU memory, not CPU, limits parallel rollouts (OOM with 3 rollouts + 1 training on 32 GB).
- A failed Hub push after training made the harness delete a finished Diffusion checkpoint → fixed (retried push, never delete a finished checkpoint); Diffusion retrained.

## Suggested next steps for the group

1. Top-up recording aimed at the 3 short edge cells, retrain ACT, re-evaluate (the full course loop once more).
2. Repeat r2's training with a second seed to see the run-to-run spread (r2 vs r4 gap).
3. Watch rollout videos of the failures (r2 and h50) to see where the grasp goes wrong.
4. Decide with the TAs whether Isaac Sim 6.0 is acceptable for the final submission.
