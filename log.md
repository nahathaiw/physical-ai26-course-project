# Cup Stacking — work log

Group 7, task `HCIS-CupStacking-SingleArm-v0`. Times are UTC (Taiwan = UTC+8).
Hugging Face uploads from this machine are made by the account logged in here (`Nahathaiwong`),
whoever runs the command.

## Summary

| | r1 | r2 (first part) | **r2 (full)** |
|---|---|---|---|
| Script | original state machine | fixed, commit `e78c30d` | fixed, commit `e78c30d` |
| Attempts → episodes | 200 → 104 (52%) | 111 → 101 (91%) | 310 → **293** (95%) |
| Seed | 100 | 200 | 200 + 201 |
| Every episode ends correctly stacked | 104 / 104 | 101 / 101 | **293 / 293** |
| Blue cup start cells covered (≥ 3 each) | 13 / 16 — far corner has **0** | 12 / 16 | **16 / 16** |
| Pink cup start cells covered | 16 / 16 | 14 / 16 | **16 / 16** |
| Lighting / task wording coverage | met / met | met / met | met / met |
| All coverage specs met | no | no | **yes** |
| Hugging Face (private) | `physicalAIgroup7/cup_stacking_r1` | `cup_stacking_r2`, commit 1 | `cup_stacking_r2`, commit 2 |

Recommendation: train on the full r2 (293 episodes).

---

## 2026-12-15

- **13:39** Pulled the course spec PDF (`9b37170`).
- **14:08** Commit `5003f40`: Toy Blocks collection config aligned with the evaluation (group task at the time).
  Toy Blocks was later dropped in favour of Cup Stacking; this commit is now unused.
- **14:23** Commit `9d8c77f` by Aryan (pulled here at 14:25): cup stacking collection aligned with the evaluation —
  cup start ranges ±0.11 m around the evaluation start positions (evaluation uses ±0.10 m), lighting
  2500–8000 / 3000–6500 K, name/color task wording 50/50, a demonstration is kept only if it meets the
  graded success check (blue cup within 2 cm in x and y, 8–10 cm above the pink cup), and filled-in specs
  in `my_specs/cup_stacking/`.
- **~14:45–16:02** Toy Blocks recordings on this machine (`toyblocks_test`, two keyboard teleop sessions).
  None produced a usable episode: the teleop sessions never pressed **N** (save), and the test run
  was killed without Ctrl+C, so its data file was never finished.

## 2026-12-16

### r1 recording (original script)

- **05:43–10:22** `scripts/datagen/generate.py`, 200 attempts, seed 100 → **104 episodes** (96 failed).
  Log: `outputs/logs/cup_stacking_r1_record.log`.
- **11:06** Uploaded to Hugging Face: `physicalAIgroup7/cup_stacking_r1` (private), 104 episodes, 61,880 frames.
- Coverage check (`scripts/store.py verify` with the 3 specs in `my_specs/cup_stacking/`):
  lighting 9/9, wording met, pink cup 16/16, **blue cup 13/16**. The three cells at the far corner
  (x 8.80–8.90, y 6.48–6.58) had **0 episodes**, because the script almost always failed there.

### Finding the cause (no data recorded)

Ran the script with extra per-step logging, 20 attempts per test, seed 7.

| Test | Blue cup start | Success |
|---|---|---|
| Original script | far corner | **1 / 20** |
| Original script | right side, near the robot | **20 / 20** |

Cause: every step of the original script had a **fixed number of frames** and never checked that the arm
had arrived. The corner is the farthest point from the robot, so the arm was still 2–5 cm away when the
gripper closed: too high and off-centre. The fingers caught the rim or missed (only 3/20 cups were lifted).
The arm never hit a joint limit, so the fixed hand angle was not the problem.

### Fixing the script (tested on a copy first, corner, seed 7, 20 attempts each)

| Version | Corner success |
|---|---|
| Original | 1 / 20 |
| Wait until the hand arrives (1 cm) before moving above / approaching the cup | 7 / 20 — every cup now picked up, but placing failed |
| + also wait during lowering onto the pink cup | **0 / 20** — the hand can't reach that target with the cup in hand, so it pushed the stack over. Dropped. |
| Wait on move above, approach and carry (1 cm) | 8 / 20 |
| + grip at 7.2 cm instead of 8 cm, + open the gripper and hold 30 steps before lifting | 12 / 20 |
| **+ arrival tolerance 0.5 cm instead of 1 cm (final)** | **20 / 20** |

Final version over the whole area (real script, seed 11): **19 / 20**.

- **16:30** Commit `e78c30d`, pushed to the group repo:
  *"Cup stacking datagen: wait for arrival before grasp/place, fix grasp and release"*.
  File: `packages/simulator/src/simulator/datagen/state_machine/cup_stacking.py`.
  1. Steps 0, 1 and 4 (move above the blue cup, approach it, carry it above the pink cup) end only when
     the hand is within **0.5 cm** of its target, with at most 200 extra frames each.
  2. Grip height **7.2 cm** (was 8 cm).
  3. Open the gripper in place and **hold 30 frames** before lifting away (last step 80 → 110 frames).
  Nothing else changed (success check, task config, data format). Episodes are a bit longer: 11–15 s, against about 10 s before.

### r2 recording, first part (fixed script)

- **14:47–18:08** Same command as r1 with seed 200, 300 attempts planned, stopped with Ctrl+C at
  100 episodes as a checkpoint. **111 attempts → 101 episodes** (failures at attempts
  12, 16, 26, 46, 56, 72, 82, 89, 93, 99). Log: `outputs/logs/cup_stacking_r2_record.log`.
- Checkpoint checks:
  - 101 episodes, 73,199 frames; data, metadata and videos consistent; no missing values.
  - **101 / 101** episodes end correctly stacked (worst offset 1.89 cm; median 0.60 cm, against 0.93 cm in r1).
  - Coverage: lighting 9/9, wording met (59 name / 42 color), **blue cup 12/16, pink cup 14/16**.
    The old corner now has 29 episodes. The short cells have 1–2 episodes each and are scattered,
    including near the robot. This is sampling, not script failures: only 84 of 101 episodes start inside
    the evaluation area because collection uses ±0.11 m.
  - Coverage figures: `stores/cup_stacking_r2/figures/`.
- **18:18** Uploaded to Hugging Face: `physicalAIgroup7/cup_stacking_r2` (private), commit message
  *"r2 part 1: 101 episodes (108 attempts, seed 200), cup stacking, fixed datagen script e78c30d"*.
  The commit message says 108 attempts. That was the log count at upload time; the full log shows 111.

### Failure check of the fixed script (no data recorded)

- 60 attempts over the full collection area (±0.11 m), seed 300: **58 / 60 (97%)**.
- Both failures: the stack was correct right before release (≤ 0.5 cm off, 9.65 cm above), then the blue
  cup got knocked off as the gripper opened. Nothing distinguished them from the 58 successes
  (cup distance, release height, centring). They started in different places, so they weren't clustered.
- Decision: **no further script changes.** Failed attempts are never saved, so they only cost time,
  and there is no cluster that would create a coverage gap.

### Housekeeping

- Stopped a Toy Blocks keyboard teleop session that had been idle for about 22 h. It ignored Ctrl+C and the normal
  shutdown request, so it was force-stopped. It had saved 0 episodes.
- Deleted all Toy Blocks recordings at the user's request (`datasets/physicalAIgroup7_1/`,
  `datasets/physicalAIgroup7_2/`, `datasets/physicalAIgroup7/toyblocks_teleop_v1`,
  `datasets/physicalAIgroup7/toyblocks_test`), freeing about 8 GB. Toy Blocks code and specs are kept.

---

### Overnight run (r2 part 2)

- Backed up the 101-episode r2 to `datasets/physicalAIgroup7/cup_stacking_r2_backup_101`.
- **18:52 (Dec 16) – 00:45 (Dec 17)** Same script and command with `--resume` and a **new seed (201)**
  (reusing seed 200 would repeat the same start positions). **199 attempts → 192 episodes (96%)**,
  no errors. Log: `outputs/logs/cup_stacking_r2_part2_record.log`.
  Watched by a 5-minute watcher (stop if < 24/30 recent successes; never triggered) and an hourly
  health check (every hour healthy, 25–39 episodes per hour).

## 2026-12-17

### Full r2 checks

- **293 episodes**, 211,722 frames, 2.2 GB. Data, metadata and 13 video files consistent; no missing values.
- The first 101 episodes are identical to the backup, so the append didn't change them.
- No two episodes share a start position, so seed 201 didn't repeat seed 200.
- **293 / 293** episodes end correctly stacked. Episode length 11–15 s.
- Coverage (`scripts/store.py verify`, 3 specs): **blue cup 16/16, pink cup 16/16, lighting 9/9,
  wording 146 name / 147 color: all specs met.** Figures: `stores/cup_stacking_r2/figures/`.
- Uploaded as the second commit on `physicalAIgroup7/cup_stacking_r2`:
  *"r2 part 2: 293 episodes total (seed 200: 101, seed 201: 192), cup stacking, datagen e78c30d, all coverage specs met"*.
  Hugging Face commit `f7c315ef` (03:14). The 101-episode version stays in the repo history as commit `a6f8424a`
  (download it with `--revision a6f8424a`).
- Kept the local backup `cup_stacking_r2_backup_101` (776 MB) for now; 29 GB of disk is free.

### Training setup

- Training runs on this machine (RTX 4090, 24 GB), on the local r2 copy (= Hugging Face commit `f7c315ef`).
- **No system FFmpeg** (installing it needs `sudo`). LeRobot's default video decoder (torchcodec) fails with
  `Could not load libtorchcodec`. Fix without installing anything: add `--dataset.video_backend=pyav`
  (PyAV ships its own FFmpeg). Checked first: both cameras decode at 480 × 640, about 0.03 s per sample.
- Weights & Biases logged in on this machine (account `nahathaiw`, workspace `nahathaiw-sigma`, project `lerobot`).
- Policy choice: **ACT first** (fits the 4090, trains fast; a 100-action chunk is about 1.7 s of motion at 60 fps).
  Diffusion Policy is the planned comparison. Task text is not needed (blue always goes on pink), so
  language-conditioned policies (GR00T, SmolVLA) are left for later.

### ACT test run (`act_r2_smoke`)

- **06:54–06:57** 2,000 steps, batch 8, chunk 100, W&B off. 12 steps/s, 5 GB GPU memory.
  Loss 11.0 (step 100) → 1.17 (step 2,000). Log: `outputs/logs/act_r2_smoke_train.log`.
- **06:58–07:03** Rollout, `eval/cup_stacking_eval.py`, 5 episodes, seed 42, headless:
  **1 / 5 succeeded** (episode 5). Pipeline check only, not a result. About 1 min per episode including startup.
  Logs: `outputs/logs/act_r2_smoke_rollout.log`, `outputs/rollout/20261217-065930.jsonl`.

### ACT full run (`act_r2_v1`)

- **07:21** Started: ACT, 100,000 steps, batch 8, `chunk_size=100`, `n_action_steps=100`, checkpoint every 20,000
  steps, PyAV decoder, W&B on (run `dt6ojg4s`: <https://wandb.ai/nahathaiw-sigma/lerobot/runs/dt6ojg4s>).
  Expected end about 10:00. Log: `outputs/logs/act_r2_v1_train.log`.

```bash
lerobot-train --dataset.repo_id=physicalAIgroup7/cup_stacking_r2 \
  --dataset.root=datasets/physicalAIgroup7/cup_stacking_r2 --dataset.video_backend=pyav \
  --policy.type=act --policy.device=cuda --policy.chunk_size=100 --policy.n_action_steps=100 \
  --policy.push_to_hub=false --batch_size=8 --steps=100000 --save_freq=20000 --log_freq=100 \
  --output_dir=outputs/train/act_r2_v1 --job_name=act_r2_v1 --wandb.enable=true
```

- Step 23,000: loss 0.056.
- **08:48** Step 53,800 (54%), about 9 steps/s; new expected end about 10:20. No errors.
- Considered training Diffusion Policy on the same GPU at the same time: it would fit (ACT uses 5 GB),
  but would not improve ACT and would slow both down. GR00T would not fit next to ACT.
  Plan: let ACT finish alone, then train Diffusion Policy afterwards (horizon tuned for 60 fps first).
- **Work split:** a teammate trains on their own GPU in parallel: Diffusion Policy first (`diffusion_r2_v1`,
  same r2 at `f7c315ef`, `--policy.horizon=64 --policy.n_action_steps=32`, PyAV decoder), then GR00T (`groot_r2_v1`).
  Checkpoints go to Hugging Face `physicalAIgroup7/<run>`; all models are evaluated here on 50 episodes, seed 42.
- **10:04** Finished: 100,000 steps in 2 h 43 min (10.2 steps/s), final loss **0.031**, no errors.
  Checkpoints at 20k, 40k, 60k, 80k, 100k.
- **10:16** Rollout of the 100k checkpoint started: 50 episodes, seed 42, headless.
  Log: `outputs/logs/act_r2_v1_100k_rollout.log`.
- **10:16–10:38** Rollout of the 100k checkpoint, 50 episodes, seed 42: **44 / 50 = 88 %**.
  Per-episode log: `outputs/rollout/20261217-101559.jsonl`. (The text log is buffered and stays empty
  until the end; the `.jsonl` shows progress.)
- **Compare** (`store.py compare`, 3 specs): the dataset covers **all 50 runs on every axis**
  (object pose 16/16 cells for both cups, lighting, wording). All 6 failures are in distribution, so
  the coverage specs do not explain them. Figures: `stores/cup_stacking_r2/figures/compare/`.
- Failure pattern found by hand, by start distance between the cups:

  | Cup distance | Eval success | Training episodes |
  |---|---|---|
  | < 16 cm | **4 / 8** | 40 / 293 (14 %) |
  | 16–25 cm | 22 / 22 | 123 |
  | > 25 cm | 18 / 20 | 130 |

  Close starts are about as common in training (14 %) as in the evaluation (16 %), so this looks like a
  harder case for the policy rather than missing data. Not yet confirmed by watching failures.
  (5 of 6 failures had the name wording, but ACT ignores the task text, so that is chance.)
- **13:27** Started three more rollouts in a row (50 episodes, seed 42 each), to finish checking ACT:
  final checkpoint with `--policy_action_horizon=50` and `=25` (re-plans more often; tests whether running all
  100 actions open loop causes the close-cup failures), and the 60k checkpoint with the default 100.
  Runner log: `outputs/logs/act_r2_v1_checks.log`.
- Results (all 50 episodes, seed 42, same starts; "close" = cups < 16 cm apart at start, 8 runs):

  | Checkpoint | Actions per prediction | Success | Close cups | Other | Rollout log |
  |---|---|---|---|---|---|
  | 100k | 100 (trained value) | 44 / 50 = 88 % | 4 / 8 | 40 / 42 | `20261217-101559.jsonl` |
  | 100k | **50** | **50 / 50 = 100 %** | **8 / 8** | **42 / 42** | `20261217-132802.jsonl` |
  | 100k | 25 | 28 / 50 = 56 % | 5 / 8 | 23 / 42 | `20261217-134831.jsonl` |
  | 60k | 100 | 30 / 50 = 60 % | 7 / 8 | 23 / 42 | `20261217-141730.jsonl` |

  - Re-planning every 50 actions (0.83 s) fixes all close-cup failures: the 100-action open-loop chunk was the cause.
  - Re-planning every 25 is much worse (hypothesis: switching between differently predicted chunks too often
    makes the arm hesitate; not checked).
  - Training longer mattered: 60k → 100k went from 60 % to 88 % at the same setting.
  - Only one seed so far; 100 % needs confirming on other starts before trusting it.
- **13:27–14:17** Results so far (100k checkpoint, 50 episodes, seed 42, same starts as the 88 % run):

  | Action horizon | Success | < 16 cm | 16–25 cm | > 25 cm | Per-episode log |
  |---|---|---|---|---|---|
  | 100 (default) | 44 / 50 = 88 % | 4 / 8 | 22 / 22 | 18 / 20 | `20261217-101559.jsonl` |
  | **50** | **50 / 50 = 100 %** | 8 / 8 | 22 / 22 | 20 / 20 | `20261217-132802.jsonl` |
  | 25 | 28 / 50 = 56 % | 5 / 8 | 14 / 22 | 9 / 20 | `20261217-134831.jsonl` |

  Horizon 50 fixes all 6 failures, including the close-cup ones, so running 100 actions open loop was
  the likely cause. Horizon 25 is much worse everywhere; why is not yet known (not watched). No errors in the logs.
  60k checkpoint (horizon 100) rollout started 14:17.

## Where things are

| What | Where |
|---|---|
| Datasets | `datasets/physicalAIgroup7/cup_stacking_r1`, `cup_stacking_r2` |
| Recording logs | `outputs/logs/cup_stacking_r1_record.log`, `cup_stacking_r2_record.log`, `cup_stacking_r2_part2_record.log` |
| Coverage results and figures | `stores/cup_stacking_r1/`, `stores/cup_stacking_r2/` |
| Specs | `my_specs/cup_stacking/*.ttl` |
| Script fix | commit `e78c30d` |
| Training runs and checkpoints | `outputs/train/act_r2_smoke/`, `outputs/train/act_r2_v1/` |
| Training and rollout logs | `outputs/logs/act_r2_*`, `outputs/rollout/*.jsonl` |
| Loss curves | W&B project `nahathaiw-sigma/lerobot` |
| Diagnostic test logs | temporary scratch folder only; the numbers are recorded in this file |

---

## Out-of-Distribution (OOD) Evaluation — 2026-12-18

### Objective

Evaluate the generalization capability of the trained ACT policy
beyond the verified positional coverage of the r2 dataset.

### Experimental Configuration

| Parameter | Configuration |
|---|---|
| Model | ACT r2 |
| Training checkpoint | 100,000 steps |
| Action horizon | 50 |
| Evaluation seed | 42 |
| Number of trials | 50 |
| Original Y-offset range | (-0.10, 0.10) m |
| Modified Y-offset range | (-0.15, -0.11) m |
| Evaluation file | eval/cup_stacking_ood_eval.py |

Both cups were positioned 1–5 cm outside the original verified
Y-position coverage. Model weights, lighting settings, X/Z
randomization settings and success criteria remained unchanged.

### Evaluation Results

| Evaluation | Success | Success Rate |
|---|---:|---:|
| In-distribution (ID) | 50/50 | 100% |
| Out-of-distribution (OOD) | 5/50 | 10% |

The success rate decreased by 90 percentage points under the
tested OOD conditions.

### Dataset Coverage Verification

| Verification Axis | Covered Trials |
|---|---:|
| Blue cup position | 0/50 |
| Pink cup position | 0/50 |
| Lighting | 50/50 |
| Object properties | 50/50 |
| Combined coverage | 0/50 |

### Positional Boundary Analysis

| Distance Beyond Blue Cup Y Coverage | Success | Success Rate |
|---|---:|---:|
| 1–2 cm | 5/13 | 38.5% |
| 2–3 cm | 0/8 | 0% |
| 3–4 cm | 0/18 | 0% |
| 4–5 cm | 0/11 | 0% |

### Findings

- All five successful OOD trials occurred within 1–2 cm of
  the verified blue cup Y-position boundary.
- All 37 trials beyond 2 cm failed.
- Failures occurred across all tested cup separation categories.
- The results suggest limited spatial generalization beyond
  the verified training coverage.

### Limitations

Both cups were shifted simultaneously, and physical reachability
was not independently verified for every tested position.
The observed positional relationship does not establish a
definitive causal failure threshold.

### Recommended Improvements

- Extend the verified Y-position range from [6.38, 6.58] m
  to [6.33, 6.58] m for both cups.
- Expand the coverage grid from 4 × 4 to 4 × 5 cells,
  maintaining the existing 5 cm cell size.
- Collect additional demonstrations in the uncovered region.
- Retrain and repeat the OOD evaluation.

These improvements are proposed future work.

### Experiment Records

- ID rollout: `outputs/rollout/20261217-132802.jsonl`
- OOD rollout: `outputs/rollout/20261218-162317.jsonl`

The original OOD rollout log was generated on GlowsAI but is
currently unavailable because the instance is inaccessible.
The reported results are preserved in terminal outputs and
experimental figure screenshots.

