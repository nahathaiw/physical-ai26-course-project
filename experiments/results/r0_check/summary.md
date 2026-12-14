# Round r0_check

- Finished: 2026-12-15 01:58:23
- Git: de078f3 (uncommitted changes), branch try-isaacsim6
- Record config: experiments/record_cfgs/eval_aligned.json
- Dataset: Nahathaiwong/toy_blocks_r0_check: episodes=4 frames=9700 fps=60 hours=0.04
- Policy: act --policy.chunk_size=100 --policy.n_action_steps=100, 200 steps, batch 8; checkpoint outputs/train/r0_check_act/checkpoints/last/pretrained_model
- W&B: 
- Rollout: 5 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 0/5 = 0.0%**

## Verification (dataset vs. spec)
```
VIOLATION 'blue_block' cell (i=0, j=0) x=[3.3, 3.32] y=[0.79, 0.81] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/0]
VIOLATION 'blue_block' cell (i=0, j=1) x=[3.3, 3.32] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/3]
VIOLATION 'blue_block' cell (i=0, j=2) x=[3.3, 3.32] y=[0.83, 0.85] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/6]
VIOLATION 'blue_block' cell (i=1, j=0) x=[3.32, 3.34] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/1]
VIOLATION 'blue_block' cell (i=1, j=1) x=[3.32, 3.34] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/4]
VIOLATION 'blue_block' cell (i=1, j=2) x=[3.32, 3.34] y=[0.83, 0.85] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/7]
VIOLATION 'blue_block' cell (i=2, j=0) x=[3.34, 3.36] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/2]
VIOLATION 'blue_block' cell (i=2, j=1) x=[3.34, 3.36] y=[0.81, 0.83] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/5]
VIOLATION 'blue_block' cell (i=2, j=2) x=[3.34, 3.36] y=[0.83, 0.85] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/8]
VIOLATION 'green_block' cell (i=0, j=0) x=[3.42, 3.44] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/0]
          ... and 17 more VIOLATION lines (all of them are in findings/*.ttl in the store)
WARNING   Episode 0: initial position of 'blue_block' at (3.309832, 0.788066) is outside the required area; it does not count toward coverage  [toy_blocks_r0_check]
WARNING   Episode 0: initial position of 'green_block' at (3.481217, 0.78219) is outside the required area; it does not count toward coverage  [toy_blocks_r0_check]
WARNING   Episode 0: initial position of 'red_block' at (3.418107, 0.685703) is outside the required area; it does not count toward coverage  [toy_blocks_r0_check]
WARNING   Episode 3: initial position of 'blue_block' at (3.328466, 0.780498) is outside the required area; it does not count toward coverage  [toy_blocks_r0_check]
RESULT: coverage spec NOT met
VIOLATION 'rect_light' cell (i=0, j=0) intensity=[2500, 4333.33] temperature=[3000, 4166.67] K has 1 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/0]
VIOLATION 'rect_light' cell (i=1, j=0) intensity=[4333.33, 6166.67] temperature=[3000, 4166.67] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/1]
VIOLATION 'rect_light' cell (i=2, j=0) intensity=[6166.67, 8000] temperature=[3000, 4166.67] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/2]
VIOLATION 'rect_light' cell (i=0, j=1) intensity=[2500, 4333.33] temperature=[4166.67, 5333.33] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/3]
VIOLATION 'rect_light' cell (i=1, j=1) intensity=[4333.33, 6166.67] temperature=[4166.67, 5333.33] K has 2 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/4]
VIOLATION 'rect_light' cell (i=2, j=1) intensity=[6166.67, 8000] temperature=[4166.67, 5333.33] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/5]
VIOLATION 'rect_light' cell (i=0, j=2) intensity=[2500, 4333.33] temperature=[5333.33, 6500] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/6]
VIOLATION 'rect_light' cell (i=1, j=2) intensity=[4333.33, 6166.67] temperature=[5333.33, 6500] K has 1 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/7]
VIOLATION 'rect_light' cell (i=2, j=2) intensity=[6166.67, 8000] temperature=[5333.33, 6500] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/8]
RESULT: coverage spec NOT met
```

## Compare (rollout vs. dataset coverage)
Full report: compare.txt. Key lines per spec:
```
Spec    : object_pose
Runs    : 5 finished, 0 succeeded
  covered: 0/5 sampled cells, 0/5 runs (0%)
  success: 0/0 covered vs 0/5 not covered
  covered: 0/4 sampled cells, 0/5 runs (0%)
  success: 0/0 covered vs 0/5 not covered
  covered: 0/4 sampled cells, 0/5 runs (0%)
  success: 0/0 covered vs 0/5 not covered
In distribution (covered on every axis: object_pose): 0/5 runs (0%)
  success 0/0 in distribution vs 0/5 outside
RESULT: the dataset does NOT cover every rollout run; see above
Spec    : image_augmentation
Runs    : 5 finished, 0 succeeded
  covered: 0/5 runs (0%)
  success: 0/0 covered vs 0/5 not covered
In distribution (covered on every axis: image_augmentation): 0/5 runs (0%)
  success 0/0 in distribution vs 0/5 outside
RESULT: the dataset does NOT cover every rollout run; see above
COMBINED (all spec files together)
In distribution on every axis (object_pose, image_augmentation): 0/5 runs (0%)
  success 0/0 in distribution vs 0/5 outside
RESULT: the dataset does NOT cover every rollout run on every axis
```
