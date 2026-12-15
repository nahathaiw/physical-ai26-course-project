# Round r4_evalaligned_merged

- Finished: 2026-12-15 11:06:52
- Git: 77955b9, branch try-isaacsim6
- Record config: experiments/record_cfgs/eval_aligned.json
- Dataset: Nahathaiwong/toy_blocks_r4_evalaligned_merged: episodes=102 frames=247350 fps=60 hours=1.15
- Policy: act --policy.chunk_size=100 --policy.n_action_steps=100, 80000 steps, batch 8; checkpoint outputs/train/r4_evalaligned_merged_act/checkpoints/last/pretrained_model
- W&B: https://wandb.ai/nahathaiw-sigma/toy_blocks_group7/runs/wvr0v6q3
- Action horizon at rollout: as trained
- Rollout: 50 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 14/50 = 28.0%**

## Verification (dataset vs. spec)
```
VIOLATION 'blue_block' cell (i=2, j=0) x=[3.34, 3.36] y=[0.79, 0.81] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/2]
VIOLATION 'red_block' cell (i=1, j=1) x=[3.38, 3.4] y=[0.71, 0.73] has 2 episode(s); needs at least 3  [spec/object_pose/red_block_grid/cell/4]
VIOLATION 'red_block' cell (i=2, j=2) x=[3.4, 3.42] y=[0.73, 0.75] has 2 episode(s); needs at least 3  [spec/object_pose/red_block_grid/cell/8]
WARNING   Episode 100: initial position of 'blue_block' at (3.340797, 0.781012) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 101: initial position of 'green_block' at (3.46876, 0.851798) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 10: initial position of 'blue_block' at (3.340895, 0.854178) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 10: initial position of 'green_block' at (3.471067, 0.786672) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 10: initial position of 'red_block' at (3.382837, 0.753581) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 11: initial position of 'green_block' at (3.461267, 0.783679) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 13: initial position of 'blue_block' at (3.296026, 0.821943) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 14: initial position of 'green_block' at (3.412161, 0.841108) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 17: initial position of 'red_block' at (3.421391, 0.719719) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
WARNING   Episode 19: initial position of 'blue_block' at (3.367295, 0.821723) is outside the required area; it does not count toward coverage  [toy_blocks_r4_evalaligned_merged]
          ... and 124 more WARNING lines (all of them are in findings/*.ttl in the store)
RESULT: coverage spec NOT met
RESULT: coverage spec met
```

## Compare (rollout vs. dataset coverage)
Full report: compare.txt. Key lines per spec:
```
Spec    : object_pose
Runs    : 50 finished, 14 succeeded
  covered: 8/9 sampled cells, 46/50 runs (92%)
  success: 14/46 covered vs 0/4 not covered
  covered: 9/9 sampled cells, 50/50 runs (100%)
  success: 14/50 covered vs 0/0 not covered
  covered: 7/9 sampled cells, 37/50 runs (74%)
  success: 12/37 covered vs 2/13 not covered
In distribution (covered on every axis: object_pose): 35/50 runs (70%)
  success 12/35 in distribution vs 2/15 outside
RESULT: the dataset does NOT cover every rollout run; see above
Spec    : image_augmentation
Runs    : 50 finished, 14 succeeded
  covered: 50/50 runs (100%)
  success: 14/50 covered vs 0/0 not covered
In distribution (covered on every axis: image_augmentation): 50/50 runs (100%)
  success 14/50 in distribution vs 0/0 outside
RESULT: the dataset covers every rollout run
COMBINED (all spec files together)
In distribution on every axis (object_pose, image_augmentation): 35/50 runs (70%)
  success 12/35 in distribution vs 2/15 outside
RESULT: the dataset does NOT cover every rollout run on every axis
```
