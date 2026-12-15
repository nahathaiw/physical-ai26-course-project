# Round r1_baseline

- Finished: 2026-12-15 13:41:55
- Git: 435078b, branch try-isaacsim6
- Record config: course defaults
- Dataset: Nahathaiwong/toy_blocks_r1_baseline: episodes=88 frames=213400 fps=60 hours=0.99
- Policy: act --policy.chunk_size=100 --policy.n_action_steps=100, 80000 steps, batch 8; checkpoint outputs/train/r1_baseline_act/checkpoints/last/pretrained_model
- W&B: https://wandb.ai/nahathaiw-sigma/toy_blocks_group7/runs/v8995i39
- Action horizon at rollout: as trained
- Rollout: 50 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 0/50 = 0.0%**

## Verification (dataset vs. spec)
```
VIOLATION 'blue_block' cell (i=0, j=0) x=[3.3, 3.32] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/0]
VIOLATION 'blue_block' cell (i=0, j=1) x=[3.3, 3.32] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/3]
VIOLATION 'blue_block' cell (i=0, j=2) x=[3.3, 3.32] y=[0.83, 0.85] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/6]
VIOLATION 'blue_block' cell (i=1, j=0) x=[3.32, 3.34] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/1]
VIOLATION 'blue_block' cell (i=1, j=1) x=[3.32, 3.34] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/4]
VIOLATION 'blue_block' cell (i=1, j=2) x=[3.32, 3.34] y=[0.83, 0.85] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/7]
VIOLATION 'blue_block' cell (i=2, j=0) x=[3.34, 3.36] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/2]
VIOLATION 'blue_block' cell (i=2, j=1) x=[3.34, 3.36] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/5]
VIOLATION 'blue_block' cell (i=2, j=2) x=[3.34, 3.36] y=[0.83, 0.85] has 2 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/8]
VIOLATION 'green_block' cell (i=0, j=0) x=[3.42, 3.44] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/0]
          ... and 17 more VIOLATION lines (all of them are in findings/*.ttl in the store)
WARNING   Episode 0: initial position of 'blue_block' at (3.435143, 0.757119) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 0: initial position of 'green_block' at (3.289024, 0.902739) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 0: initial position of 'red_block' at (3.510536, 0.907723) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 10: initial position of 'blue_block' at (3.370117, 0.755161) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 10: initial position of 'green_block' at (3.220488, 0.952999) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 10: initial position of 'red_block' at (3.544777, 0.928678) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 11: initial position of 'blue_block' at (3.420856, 0.837913) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 11: initial position of 'green_block' at (3.256828, 0.904365) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 11: initial position of 'red_block' at (3.48093, 0.921395) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
WARNING   Episode 12: initial position of 'blue_block' at (3.372322, 0.779741) is outside the required area; it does not count toward coverage  [toy_blocks_r1_baseline]
          ... and 252 more WARNING lines (all of them are in findings/*.ttl in the store)
RESULT: coverage spec NOT met
VIOLATION 'rect_light' cell (i=0, j=0) intensity=[2500, 4333.33] temperature=[3000, 4166.67] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/0]
VIOLATION 'rect_light' cell (i=1, j=0) intensity=[4333.33, 6166.67] temperature=[3000, 4166.67] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/1]
VIOLATION 'rect_light' cell (i=2, j=0) intensity=[6166.67, 8000] temperature=[3000, 4166.67] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/2]
VIOLATION 'rect_light' cell (i=0, j=1) intensity=[2500, 4333.33] temperature=[4166.67, 5333.33] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/3]
VIOLATION 'rect_light' cell (i=2, j=1) intensity=[6166.67, 8000] temperature=[4166.67, 5333.33] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/5]
VIOLATION 'rect_light' cell (i=0, j=2) intensity=[2500, 4333.33] temperature=[5333.33, 6500] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/6]
VIOLATION 'rect_light' cell (i=2, j=2) intensity=[6166.67, 8000] temperature=[5333.33, 6500] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/8]
```

## Compare (rollout vs. dataset coverage)
Full report: compare.txt. Key lines per spec:
```
Spec    : object_pose
Runs    : 50 finished, 0 succeeded
  covered: 0/9 sampled cells, 0/50 runs (0%)
  success: 0/0 covered vs 0/50 not covered
  covered: 0/9 sampled cells, 0/50 runs (0%)
  success: 0/0 covered vs 0/50 not covered
  covered: 0/9 sampled cells, 0/50 runs (0%)
  success: 0/0 covered vs 0/50 not covered
In distribution (covered on every axis: object_pose): 0/50 runs (0%)
  success 0/0 in distribution vs 0/50 outside
RESULT: the dataset does NOT cover every rollout run; see above
Spec    : image_augmentation
Runs    : 50 finished, 0 succeeded
  covered: 10/50 runs (20%)
  success: 0/10 covered vs 0/40 not covered
In distribution (covered on every axis: image_augmentation): 10/50 runs (20%)
  success 0/10 in distribution vs 0/40 outside
RESULT: the dataset does NOT cover every rollout run; see above
COMBINED (all spec files together)
In distribution on every axis (object_pose, image_augmentation): 0/50 runs (0%)
  success 0/0 in distribution vs 0/50 outside
RESULT: the dataset does NOT cover every rollout run on every axis
```
