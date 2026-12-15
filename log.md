# Project Log: Group 7, Robot Learning from Evaluation Feedback

Task: **Toy Blocks Collection** (`HCIS-ToyBlocksCollection-SingleArm-v0`)
Machine: shared lab machine `fawkes`, user `proj_avatar`
Repo: fork `https://github.com/nahathaiw/physical-ai26-course-project` (`origin`), course repo `HCIS-Lab/physical-ai26-course-project` (`upstream`, fetch only)

Newest entries at the bottom. Times are local (Taiwan, UTC+8).

---

## Machine summary

| Item | Value |
|---|---|
| OS | Ubuntu 24.04.3 LTS, glibc 2.39 |
| CPU / RAM | Intel i5-14400F (16 threads), 62 GB |
| GPU | 1× NVIDIA RTX 5090, 32 GB, driver 595.112.07 |
| Disk | 3.7 TB shared by all users, ~2.5 TB free |
| Users | 14 accounts share this machine and GPU. Check `nvidia-smi` before long jobs. |
| Display | No desktop session (login screen only). Over SSH, Isaac Sim runs `--headless` only. |
| sudo | Not available to us |

---

## 2026-12-15

### Setup

- Deleted the old project folder (a clean clone of the course repo with no local work) and re-cloned our fork.
- `make install-gen` → `.venv` (general environment: training, verification). ✅
- `make install-sim` → `.venv-sim` (Isaac Sim 5.1.0, Python 3.11). ✅
- `make test`: 135 passed, 1 failed.
  - `tests/test_rollout_comparison.py::test_rollout_writes_log_after_each_reset` fails because the test looks for exact text in `scripts/rollout.py` that the course authors' later commits changed. Stale course test; safe to ignore.

### Fix: video decoding for training (torchcodec / FFmpeg)

- Problem: LeRobot decodes dataset videos with `torchcodec`, which needs FFmpeg *shared libraries*. The machine only has a static `ffmpeg` binary (`~/.local/bin/ffmpeg`), and we have no sudo.
- Fix: installed FFmpeg 7 libraries into a user conda env `~/.conda/envs/ffmpeg7`, and made only `.venv` load them at Python startup:
  - `.venv/lib/python3.11/site-packages/_ffmpeg7_preload.py`
  - `.venv/lib/python3.11/site-packages/zz_ffmpeg7_preload.pth`
- Rejected alternative: a global `LD_LIBRARY_PATH` in `~/.bashrc`. That conda folder also contains GL/EGL/Vulkan/libstdc++/libtbb copies that could break Isaac Sim.
- ⚠️ If `.venv` is ever deleted and reinstalled, these two files must be recreated.

### Accounts

- Hugging Face: logged in as **Nahathaiwong** with a **Write** token (`fawkes-physicalai-proj-yay`). The first token was fine-grained read-only and could not upload.
- `export HF_USER=Nahathaiwong` added to `~/.bashrc`.
- Weights & Biases: logged in as **nahathaiw** (entity `nahathaiw-sigma`).

### Course hotfix announcement (joint damping, seeding, re-render)

- Checked: our fork already contains the hotfix (local = origin = upstream = `60e3e6e`). Nothing to merge.
- Verified in code: `use_joint_position_actions()` sets damping 10 via `set_franka_joint_damping(...)` and `num_rerenders_on_reset = 5` (`packages/simulator/src/simulator/tasks/template/single_arm_franka_cfg.py:258,260`).
- Reminder: custom state machines must NOT call `write_joint_damping_to_sim` / `write_joint_stiffness_to_sim`.

### Task choice

- Chose **Toy Blocks Collection**. It's the most interesting task with the richest failure analysis (3 objects, a basket, color vs. shape wording). Cost: 60 s episodes, the hardest of the three.

### Problem: Isaac Sim 5.1.0 crashes on this machine

- Test: `generate.py`, 3 demos, headless → segfault (exit 139) ~7 s after start, before the task loads.
- A bare `SimulationApp({"headless": True})` crashes the same way, so the course code is not the cause.
- Crash location: `librtx.scenedb.plugin.so` (`carbOnPluginStartup`) during RTX renderer init.
- Cause: known Isaac Sim **5.1.0** bug on Blackwell GPUs (RTX 50-series) with the 595 driver branch. Maintainer: "a 5.1.0-specific issue … Isaac Sim 6.0.0 is the fix". The validated driver for 5.1 is 580.65.06.
  - https://github.com/isaac-sim/IsaacSim/issues/677
  - https://github.com/isaac-sim/IsaacSim/issues/912
- Options considered:
  1. GlowsAI for simulation and this machine for training (course-supported). **Waiting for GlowsAI credentials.**
  2. Downgrade the driver to 580. Needs an admin and affects all 14 users. Not our call.
  3. Isaac Sim 6.0. Not the course's pinned version, so we need TA approval for graded work. **Trying it as an experiment.**
- Emailed the TAs: GlowsAI credentials not yet received (registered 14 Dec), reported the crash, and asked whether Isaac Sim 6.0 is allowed.

### Experiment: Isaac Sim 6.0 (branch `try-isaacsim6`, local only, not pushed)

Setup, kept fully separate from the course setup:
- Git branch `try-isaacsim6`. `main`, `.venv` and `.venv-sim` are untouched.
- New env `.venv-sim6` (in `.git/info/exclude`, so never committed). Python **3.12** (uv-managed; Isaac Sim 6 requires 3.12).
- Installed:
  - `isaacsim[all,extscache]==6.0.0` with `--extra-index-url https://pypi.nvidia.com --index-strategy unsafe-best-match`
  - The course's Isaac Lab 2.3.2 (`isaaclab`, `isaaclab_assets`, `isaaclab_tasks`, editable) + `packages/simulator` (pulls LeIsaac 0.4.0, LeRobot 0.4.4)
  - Constraints: `isaacsim==6.0.0.0`, `torch==2.10.0`. Override: `numpy==2.3.1` (Isaac Lab 2.3.2 declares `numpy<2`, but Isaac Sim 6 and LeRobot need numpy 2).
  - Skipped `isaaclab_rl`, `isaaclab_mimic`, `isaaclab_contrib`: not used by the course code or LeIsaac, and `isaaclab_rl` conflicts with LeRobot's `packaging` pin.
  - Added the other packages from `requirements-sim.txt` that were missing (e.g. `h5py`, `rich`, `hydra-core`, `moviepy`, `timm`, `peft`). Skipped `flash-attn`, `egl-probe`, `hpp-fcl`, `cmeel-tinyxml`, `decord`, `cwevals` and `gunicorn` (heavy builds or not needed).
- Final versions: isaacsim 6.0.0, isaaclab 2.3.2 (0.54.3), leisaac 0.4.0, lerobot 0.4.4, torch 2.10.0+cu128 (CUDA OK), numpy 2.3.1.

Results:
- ✅ A bare Isaac Sim 6.0 headless start plus 30 rendered frames runs with **no crash** (5.1 crashed here).
- ❌ First `generate.py` attempt: `ModuleNotFoundError: No module named 'h5py'` → fixed by installing the missing packages above.
- ✅ Second `generate.py` attempt (3 demos, headless, seed 0, dataset `Nahathaiwong/toy_blocks_smoketest_sim6`): **3/3 successful episodes**, ~10 min including the first start.
  - Dataset loads in `.venv` (LeRobot 0.4.4): 3 episodes, 7275 frames at 60 fps, each episode 2425 frames (40.4 s).
  - Cameras front + wrist at 480×640, state (9,), action (8,). Matches the rollout contract.
  - Verification columns present: `object_position.{green,blue,red}_block`, `lighting.rect_light`, `object_color.*`, `task_index`.
  - `scripts/store.py ingest` works on it (3 episodes, objects blue/green/red_block). The test store was deleted afterwards.
  - Videos: `datasets/Nahathaiwong/toy_blocks_smoketest_sim6/videos/observation.images.{front,wrist}/chunk-000/file-000.mp4` (all episodes in one file per camera).
  - Log noise: one `[Error] omni.physx.tensors.plugin: Failed to get a valid attached USD stage id ... kinematic bodies` at startup. The run still worked; watch whether it matters.
  - Side file `datasets/dataset.hdf5` (8 KB) is written by `--record` alongside the LeRobot dataset; can be deleted.
- Note: `uv run` re-syncs `.venv` to `uv.lock` (it reinstalled 2 packages). The torchcodec/FFmpeg preload still works afterwards (checked).

### Problem + fix: training fails on the RTX 5090 (PyTorch build has no Blackwell kernels)

- Test training (ACT, 1000 steps, on the 3 test episodes) failed: `RuntimeError: CUDA error: no kernel image is available for execution on the device`.
- Cause: the course's training env `.venv` installs `torch==2.7.0` from PyPI, the **CUDA 12.6** build, compiled only up to `sm_90`. The RTX 5090 is `sm_120` (Blackwell). Not related to Isaac Sim; it would block training on any RTX 50-series GPU.
- Fix (branch `try-isaacsim6`): in `pyproject.toml`, take `torch` and `torchvision` from the official PyTorch **cu128** index (same version 2.7.0, so the course's flash-attn wheel for torch 2.7 still matches), then `uv lock && uv sync`.
  - `uv.lock` diff: only torch 2.7.0 → 2.7.0+cu128, torchvision → 0.22.0+cu128, and the nvidia-*-cu12 CUDA libraries 12.6 → 12.8.
  - Checked: GPU kernels run, `flash_attn 2.8.3.post2` imports, torchcodec still decodes video.
- ✅ Test training then worked: 1000 steps in ~52 s (**~19.4 steps/s**, batch 8). The default 100k steps ≈ 1.5 h on this GPU.
  - Command: `lerobot-train --dataset.repo_id=Nahathaiwong/toy_blocks_smoketest_sim6 --dataset.root=datasets/Nahathaiwong/toy_blocks_smoketest_sim6 --policy.type=act --policy.device=cuda --policy.chunk_size=100 --policy.n_action_steps=100 --policy.push_to_hub=false --steps=1000 --save_freq=1000 --output_dir=outputs/train/smoketest_act --job_name=smoketest_act --wandb.enable=false`
  - Checkpoint: `outputs/train/smoketest_act/checkpoints/last/pretrained_model` (test only).
- Worth telling the TAs: other groups training on RTX 50-series GPUs will hit this too.

### End-to-end check: rollout on Isaac Sim 6.0 ✅

- `scripts/rollout.py` with the 1000-step test checkpoint, 3 episodes, headless: ran cleanly, **0/3** (expected for a test policy), printed the final success rate and wrote `outputs/rollout/20261215-013715.jsonl`.
- With 1 env, a Toy Blocks rollout takes ~2–3 min per episode (60 s simulated). Use `--num_envs` to parallelize.
- **Every stage of the course pipeline now works on this machine**: record → dataset → verify → train → rollout → compare.

### Plan, specs and experiment harness (solo fallback track)

- Decision (Nahathai): run the whole project solo tonight as a fallback; the group can redo it together later.
- `PLAN.md`: goal, timeline until the 16:00 meeting, decision rules.
- Key finding: the course's **recording defaults do not match the evaluation** (block start areas, light 4500–5500 vs 2500–8000, 5300–5900 K vs 3000–6500 K, wording 99/1 vs 50/50 name/color). Round 1 uses the defaults (baseline); round 2 aligns the recording with the evaluation.
- Specs `my_specs/` (proposal, the group can change them):
  - `object_pose.ttl`: per block, the eval start area (center ± 3 cm): green x 3.42–3.48, y 0.79–0.85; blue x 3.30–3.36, y 0.79–0.85; red x 3.36–3.42, y 0.69–0.75. 3×3 grid (2 cm cells), ≥ 3 episodes per cell.
  - `image_augmentation.ttl`: intensity 2500–8000, temperature 3000–6500 K, 3×3 bins, ≥ 3 per cell.
- Task config change: optional `TOYBLOCKS_RECORD_CFG` JSON override for the recording randomization (spec §5.4.3). Unset = shipped defaults; rollout never reads it.
- Harness `experiments/`: `run_round.sh` (record → upload → verify → train → rollout → compare → summary; resumable with step markers), `run_chain.sh` (rounds in tmux session `group7`), round configs in `experiments/rounds/`, `experiments/record_cfgs/eval_aligned.json`.
- Self-test round `r0_check` (4 eval-aligned attempts, 200 train steps, 5 rollouts, no uploads): all steps work. 4/4 recorded, verification and compare reports produced (coverage not met, as expected with 4 episodes), 0/5 rollout.
  - Timing: recording 4 attempts in 4 parallel envs ≈ 8 min including startup; rollout 5 episodes in 5 envs ≈ 3 min.
- Commits on `try-isaacsim6` (local, not pushed): `de078f3` (setup, specs, harness, plan, log), `6688868` (harness tweaks: 8 recording envs, 10 rollout envs).

### Rounds 1–2 started (01:58)

- `bash experiments/run_chain.sh r1_baseline r2_evalaligned` → tmux session `group7`.
- Both rounds: 100 attempts, 8 parallel recording envs, ACT (chunk 100), 80k steps, batch 8; rollout 50 episodes, 10 envs, seed 42. Datasets and policies are pushed to the Hub as private repos; W&B project `toy_blocks_group7`.
- r1_baseline: course-default recording, seed 1. r2_evalaligned: `record_cfgs/eval_aligned.json`, seed 2.

### Using the GPU more: rounds in parallel, Round 3, crash backup (02:05–02:12)

- Observation: during recording the GPU sits at ~1–20%. Recording is CPU-bound: one Python process (state machine + IK + per-frame image writing) on ~1 core, and the CPU governor is `powersave` (no sudo to change it). Throughput ≈ 100 attempts in ~2–2.5 h with 8 envs.
- Fix: run rounds **in parallel** (16 CPU threads, 32 GB GPU):
  - Round 2 recording started at 02:07 in tmux `group7-r2`, next to Round 1 (`group7`).
  - New **Round 3** (`r3_evalaligned_diffusion`, tmux `group7-r3`): **Diffusion Policy on Round 2's dataset**. One change vs Round 2 (the policy). Waits for Round 2's verification, then trains alongside Round 2's ACT.
- Parallel vs serial changes only wall-clock time, not results: fixed 1/60 s simulation steps; same training steps/batch/data; rollout episodes depend only on seed + episode index (course hotfix).
- Harness additions: per-round lock, `WAIT_FOR`, `SKIP_VERIFY`, fallback overrides, global heavy-step lock (`SERIAL=1` = run alone). The runner file is replaced by rename (never edited in place) so running rounds aren't disturbed.
- Crash risk estimate tonight: ~20–30% that something crashes at least once (Isaac Sim with many envs, RAM: 62 GB total and one recording process uses ~13 GB). Backup: `experiments/supervise.sh` in tmux `group7-supervisor` retries a stopped round at levels: (1) run alone, (2) alone + half the envs, (3) alone + 1 env. Each retry resumes after the last finished step; an unloadable dataset is moved aside and re-recorded.
- Expected finish: Round 1 ~6:15, Round 2 ~6:30, Round 3 ~8–9 am (if nothing crashes).

### Observation: the state machine succeeds only ~50% of attempts with 8 parallel envs (02:55)

- At 02:54: Round 1 had 17 episodes saved after ~32 attempts, Round 2 had 11 after ~24. The 1-env (3/3) and 4-env (4/4) tests had 100%.
- Likely cause, from the code: in `scripts/datagen/generate.py`, the fall check `_any_object_fell` uses `torch.any` over **all envs**. If one env drops a block off the table, the whole lockstep round of 8 is aborted, and the other envs (mid-task) are judged as failures. The docstring says each env is judged on its own, but this check is global. (`check_early_failure` in the state machine also uses `.all()` over envs, but generate.py doesn't call it.)
- Other cause: genuine scripted-grasp failures (thin bridge/triangle meshes, blocks landing on the box edge).
- To confirm: per-batch "Round done: k/8" lines (stdout was buffered; they appear when recording ends ~05:00). All-or-nothing batches → global fall-abort; spread-out counts → grasp failures.
- Effect: only fewer episodes per hour (~50 per 100 attempts); only successful episodes are saved, so data quality is unaffected. Round 2 may not fully meet the coverage spec → a top-up round is likely.
- Harness: Python output is now unbuffered for future runs (`0ebc88d`).

### Fix: one dropped block no longer cancels a whole parallel batch (03:05)

- Measured throughput: 1 env ≈ 22 episodes/h (100% success); 8 envs ≈ 19 episodes/h per process (~50% success). With the global fall-abort, parallel recording was no faster.
- Change in `scripts/datagen/generate.py` (`_any_object_fell`): the round is only cut short when **every** env has a fallen object. An env that dropped a block keeps running and fails the success check at the end of the round on its own. With 1 env, the behavior is unchanged.
- Checked with fake envs: 1 env fell → abort (as before); 8 envs, one fell → continue; all fell → abort.
- Applies to new recordings only (the running Round 1/2 processes keep the old code). Expected ≈ 35 episodes/h per 8-env process. Worth reporting to the TAs (course script bug with `--num_envs > 1`).

### First batch with the fall-check fix (03:19)

- Top-up recording `r2b_evalaligned_topup` (eval-aligned settings, seed 3, 48 attempts, 8 envs, record + verify only), started 03:04 in tmux `group7-r2b`. It's the first run with the fixed `generate.py`.
- First batch: **Round done: 5/8 envs succeeded** (envs 0, 2, 3, 4, 5). No whole-batch abort.
- Conclusion so far: the global fall-abort was part of the problem, but the scripted robot itself also fails ~35–40% with eval-aligned positions (1 batch = small sample).
- Added a diagnostic to `generate.py` (`_print_failure_details`): for every failed env, it prints each block's offset from the box, or "fell" / "in box". Future recordings only.
- RAM at 03:19: 36 of 62 GB used (3 recordings in parallel).

### Round 4 and action-horizon rollouts queued (04:17)

- Harness options added: `MERGE_FROM` (build the round's dataset by merging local datasets with LeRobot's `merge_datasets`; tested on the two small test datasets: 3 + 4 → 7 episodes, verification columns kept), `POLICY_FROM` (evaluate another round's checkpoint, no training), `ACTION_HORIZON` (rollout `--policy_action_horizon`), several `WAIT_FOR` entries.
- **Round 4** `r4_evalaligned_merged`: ACT on Round 2 + top-up r2b merged (~95 eval-aligned episodes). One change vs Round 2: dataset size. Waits for Round 2's verify and r2b to finish.
- **Horizon rollouts** `r2_h50`, `r2_h25`: Round 2's trained ACT (chunk 100) re-planning every 50 / 25 actions instead of 100. No training. Chained one after another after Round 2's rollout, so at most 2–3 simulators run at once (each ~13 GB RAM).
- Second supervisor `group7-supervisor2` covers r4, r2_h50, r2_h25 (same fallback levels).
- Expected: Round 4 result ~9:30–10:30 (4 trainings share the GPU 5:20–7:00); h50 ~7:45, h25 ~8:15.

### Recording done, verification results (05:46–05:49)

| Dataset | Attempts | Saved | Pose spec (27 cells) | Lighting spec (9 cells) |
|---|---|---|---|---|
| r1_baseline (course defaults) | 104 | 88 (85%) | (verify after upload) | |
| r2_evalaligned | 104 | 73 (70%) | NOT met: 5 cells short (1 blue, 4 red) | **met** |
| r2b top-up (fixed script) | 48 | 29 (60%) | NOT met (alone, expected) | NOT met |
| r4 merged (r2 + r2b) | | 102 | NOT met: **3 cells short** (blue x 3.34–3.36 y 0.79–0.81: 1 ep; red 2 cells: 2 eps) | **met** |

- Per-batch results of Round 1 (old script): 6,6,5,8,6,7,6,8,7,6,8,7,8 of 8. Round 2: 5,6,6,6,7,7,7,5,4,4,5,5,6. **Correction:** batches were spread out, not all-or-nothing, so the global fall-abort rarely fired. The earlier "~50%" was a counting artifact (episodes are written to disk with a delay). The fix is still correct, but the real cause of failures is the scripted robot itself, which fails more at the eval-aligned positions (70%) than at the course defaults (85%).
- Many WARNINGs: our recording samples ±4 cm around each eval center, the spec area is ±3 cm, so episodes in the outer ring don't count toward coverage (by design, slightly wider data).
- The short cells are on the edges of the area (red block toward larger x/y, blue toward larger x). Possibly harder grasp positions for the scripted robot. A small targeted top-up could fill them later.
- 05:47–05:48: training started for r2 (ACT), r3 (Diffusion on r2), r4 (ACT on merged). r1 trains after its upload + verify.

### Training progress (07:50)

- Round 1 verification (course-default data vs our eval-area spec): **NOT met for both specs**, 20 violations shown + 17 more (9 blue, 1 green, 7 light listed): expected, since the default recording area and lighting barely overlap the eval's. This is the baseline's coverage gap.
- 4 trainings share the GPU (100% util, 27 of 32 GB): ACT r1/r2/r4 at 36–38K of 80K steps (~0.3K steps/min each), Diffusion r3 at 24K. Slower than my estimate (4 jobs instead of 3 on the GPU).
- Revised: ACT trainings done ~10:15, rollouts r1/r2/r4 ~10:15–10:50; horizon h50 ~11:20, h25 ~11:50; Diffusion faster once alone, done ~11:00, rollout ~11:30. Everything ≈ 12:00, before the 16:00 meeting.

### First crash, handled by the supervisor (10:14)

- 10:11–10:15: ACT training finished for r2, r4, r1 (W&B runs `9753brdg`, `wvr0v6q3`, `v8995i39`). All three rollouts (10 envs each, ~10–12 GB GPU each) started at once next to the Diffusion training (~12 GB) → **CUDA out of memory** in r2's and r1's rollouts. r4's rollout survived.
- The supervisor retried both at level 1 (SERIAL=1: run alone). They wait for r4's rollout to finish, then run one at a time. Training checkpoints are kept, only the rollout reruns.
- Lesson: GPU memory, not CPU, limits parallel rollouts: at most ~2 rollouts with 10 envs next to one training on 32 GB.
- Expected: r4 result ~10:45, r1/r2 ~11:10–11:40, h50/h25 ~12:00–12:30, r3 ~12:30.

### First result: Round 4 = 14/50 (28%) (11:07)

- Round 4 (ACT, 102 eval-aligned episodes, 80k steps): **14/50 = 28%** on the eval file (seed 42).
- Compare (rollout vs dataset coverage): runs whose block positions are covered by the dataset succeed **12/35 = 34%**, runs outside the covered cells succeed **2/15 = 13%**. Lighting covers 50/50 runs. Per block: covered runs 92% / 100% / 74% (the third, with 2/13 success outside, is where the short edge cells are).
- → Coverage matters: closing the remaining short cells should help. Concrete next step: a small top-up aimed at those cells.
- **Harness bug fixed:** the success parser counted `"status": "success"`, but rollout.py writes `"succeeded"`, so every result showed 0%. Fixed in `run_round.sh`; `experiments/fix_success.sh` corrects already-finished rounds (r4 corrected; r0_check really was 0/5). Rounds still running use the old file, so tmux `group7-fixsuccess` re-runs the fix every minute.

### Round 2 = 34/50 (68%); Diffusion checkpoint lost and retrained; re-test queued (11:30–11:45)

- **Round 2** (ACT, 73 eval-aligned episodes): **34/50 = 68%** (rerun alone after the 10:14 OOM). Compare: in-distribution 13/24, outside 21/26, so in this round the coverage pattern of Round 4 does **not** repeat. With ~25 runs per group, the in/out split is noisy.
- Round 2 (68%) vs Round 4 (28%, same kind of data + 29 episodes) is a big gap. Checked the merged dataset: frames, images, actions and timestamps are identical to the sources → not a merge bug. Queued **r4_rerun**: the same Round 4 checkpoint re-tested with only one rollout on the GPU (Round 4's first test ran next to 2 rollouts + a training).
- **Diffusion (Round 3) lost:** training finished 80k steps at 11:01, then the Hub push failed (DNS: `Failed to resolve 'huggingface.co'`), lerobot-train exited non-zero, and the supervisor's retry ran `rm -rf` on the training dir. Harness fixed: training pushes are separate with 3 tries and never fail the step; a finished checkpoint (`.train_complete`) is never deleted. Diffusion retraining started 11:34 (≈ 9.5 steps/s → ~14:00, rollout ~14:30).
- To avoid another GPU OOM, the tests now run one after another next to the Diffusion training: h50 (running) → Round 1 → h25 → r4_rerun. Round 1's config got `WAIT_FOR=r2_h50:rollout`. Supervisors 1 and 2 were replaced by `group7-supervisor3` (r3, r1, h50, h25) and `group7-supervisor4` (r4_rerun).

### Horizon 50 = 0/50; queue reordered (12:39)

- **r2_h50** (Round 2's checkpoint, re-planning every 50 actions instead of 100): **0/50** (every 10-episode batch 0/10). No errors in the log; `--policy_action_horizon` sets ACT's `n_action_steps` and rebuilds the queue as expected. Same model with 100 → 34/50. Hypothesis: a re-plan halfway through a motion doesn't line up with the previous chunk (jerky arm). To confirm: watch a rollout video.
- Rollouts take ~65 min next to the Diffusion training (not ~25). To get the meeting-critical results first: Round 1 (running) → r4_rerun → h25 (lowest priority). Diffusion's own rollout (~14:00) will run next to r4_rerun (2 rollouts, no training: fits in GPU memory).

### Round 1 = 0/50; meeting summary drafted (13:45)

- **Round 1** (ACT on 88 course-default episodes): **0/50**. Compare: 0/50 eval runs fall in its dataset's pose coverage (0/9 sampled cells per block), lighting 10/50. Headline: baseline 0% vs eval-aligned 68%.
- `experiments/MEETING.md`: one-page summary for the 16:00 group meeting (pending rows filled in as rounds finish).

### Round 4 re-test = 14/50 again (14:28)

- r4's checkpoint re-tested with less load on the GPU: **14/50**, same outcome as the first test on 46/50 episodes → rollouts are reproducible, GPU load doesn't matter. The r2 (68%) vs r4 (28%) gap comes from training, not testing.
- Diffusion (r3) rollout at 1/30 after three batches; h25 started 14:27.

### Round 3 (Diffusion) = 1/50 (14:52)

- Diffusion Policy on Round 2's data (80k steps, batch 8, default config): **1/50 = 2%**, vs ACT 34/50 on the same data. W&B `0r8h75j0`.
- h25 at 0/40 after 4 batches.

### All rounds finished (15:02)

| Round | Policy / change | Data | Success (50 eps, seed 42) |
|---|---|---|---|
| r1_baseline | ACT 80k | 88 eps, course defaults | 0/50 |
| **r2_evalaligned** | ACT 80k | 73 eps, eval-aligned | **34/50 (68%)** |
| r4_evalaligned_merged | ACT 80k | 102 eps (r2 + top-up) | 14/50 (re-test 14/50) |
| r3_evalaligned_diffusion | Diffusion 80k | r2's data | 1/50 |
| r2_h50 / r2_h25 | r2's ACT, re-plan every 50 / 25 | — | 0/50 / 0/50 |

- Best policy: `outputs/train/r2_evalaligned_act/checkpoints/last/pretrained_model` (HF: `Nahathaiwong/r2_evalaligned_act`, private).
- All tmux sessions `group7*` closed. Meeting summary: `experiments/MEETING.md`.

**Conclusion:** on this machine, the course pipeline (state-machine recording → LeRobot dataset → verification ingest) works on Isaac Sim 6.0 with the course's Isaac Lab 2.3.2. Still needs the TAs' OK before using 6.0 data for graded results, because the private evaluation runs on 5.1.

How to run with Isaac Sim 6 (simulator shell):
```bash
conda deactivate                      # if (base) is active
SIM_VENV=$PWD/.venv-sim6 make launch-sim   # same as make launch-sim, but with the Isaac Sim 6 env
```

How to undo the whole experiment:
```bash
git checkout main
rm -rf .venv-sim6
git branch -D try-isaacsim6
```

### Viewing runs

- Headless runs can't be watched live. Recorded episodes are MP4s under `datasets/<HF_USER>/<repo>/videos/` and can be opened directly in VS Code (Remote-SSH).
- `lerobot-dataset-viz` can serve a web viewer; VS Code forwards the port so it opens on `localhost`.
- Possible later: Isaac Sim WebRTC livestream (`--livestream 2`, NVIDIA streaming client). Needs a direct network path to `fawkes` (UDP 47998), so it probably only works on campus or VPN. Untested.

---

## Open items

- [x] Smoke test on Isaac Sim 6.0: 3/3 successful, dataset valid.
- [ ] Test `scripts/rollout.py` on Isaac Sim 6.0 (needs a trained checkpoint, or a tiny test-train first).
- [ ] TA reply: Isaac Sim 6.0 allowed? GlowsAI credentials?
- [ ] Delete the test dataset (`datasets/Nahathaiwong/toy_blocks_smoketest_sim6`) and `datasets/dataset.hdf5` once done.
- [ ] Don't commit `course_spec.pdf` (currently untracked in the repo root).
- [ ] Fill in `specs/toy_blocks_collection/*.ttl` → `my_specs/` (at least Object Poses).
- [ ] First real data collection (state machine) once the simulator works.
