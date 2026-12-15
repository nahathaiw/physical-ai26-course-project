# Round r2b_evalaligned_topup (record only)

- Finished: 2026-12-15 04:46:35
- Dataset: Nahathaiwong/toy_blocks_r2b_evalaligned_topup: episodes=29 frames=70325 fps=60 hours=0.33

```
Round done: 5/8 envs succeeded (envs [0, 2, 3, 4, 5]).
Round done: 7/8 envs succeeded (envs [0, 1, 2, 4, 5, 6, 7]).
Round done: 4/8 envs succeeded (envs [2, 5, 6, 7]).
Round done: 5/8 envs succeeded (envs [0, 3, 5, 6, 7]).
Round done: 4/8 envs succeeded (envs [1, 2, 5, 6]).
Round done: 4/8 envs succeeded (envs [0, 1, 3, 6]).
```

```
VIOLATION 'blue_block' cell (i=0, j=0) x=[3.3, 3.32] y=[0.79, 0.81] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/0]
VIOLATION 'blue_block' cell (i=0, j=1) x=[3.3, 3.32] y=[0.81, 0.83] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/3]
VIOLATION 'blue_block' cell (i=1, j=0) x=[3.32, 3.34] y=[0.79, 0.81] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/1]
VIOLATION 'blue_block' cell (i=1, j=2) x=[3.32, 3.34] y=[0.83, 0.85] has 1 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/7]
VIOLATION 'blue_block' cell (i=2, j=0) x=[3.34, 3.36] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/2]
VIOLATION 'blue_block' cell (i=2, j=2) x=[3.34, 3.36] y=[0.83, 0.85] has 2 episode(s); needs at least 3  [spec/object_pose/blue_block_grid/cell/8]
VIOLATION 'green_block' cell (i=0, j=0) x=[3.42, 3.44] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/0]
VIOLATION 'green_block' cell (i=0, j=1) x=[3.42, 3.44] y=[0.81, 0.83] has 2 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/3]
VIOLATION 'green_block' cell (i=0, j=2) x=[3.42, 3.44] y=[0.83, 0.85] has 0 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/6]
VIOLATION 'green_block' cell (i=1, j=0) x=[3.44, 3.46] y=[0.79, 0.81] has 0 episode(s); needs at least 3  [spec/object_pose/green_block_grid/cell/1]
          ... and 9 more VIOLATION lines (all of them are in findings/*.ttl in the store)
WARNING   Episode 0: initial position of 'blue_block' at (3.298382, 0.815659) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 11: initial position of 'blue_block' at (3.294939, 0.818008) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 13: initial position of 'green_block' at (3.461028, 0.851727) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 13: initial position of 'red_block' at (3.428284, 0.756245) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 14: initial position of 'green_block' at (3.453859, 0.850327) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 15: initial position of 'blue_block' at (3.335289, 0.856582) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 15: initial position of 'red_block' at (3.428093, 0.718722) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 16: initial position of 'blue_block' at (3.341217, 0.85213) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 16: initial position of 'green_block' at (3.480402, 0.807801) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
WARNING   Episode 17: initial position of 'red_block' at (3.354552, 0.758397) is outside the required area; it does not count toward coverage  [toy_blocks_r2b_evalaligned_topup]
          ... and 24 more WARNING lines (all of them are in findings/*.ttl in the store)
RESULT: coverage spec NOT met
VIOLATION 'rect_light' cell (i=0, j=1) intensity=[2500, 4333.33] temperature=[4166.67, 5333.33] K has 2 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/3]
VIOLATION 'rect_light' cell (i=1, j=1) intensity=[4333.33, 6166.67] temperature=[4166.67, 5333.33] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/4]
VIOLATION 'rect_light' cell (i=1, j=2) intensity=[4333.33, 6166.67] temperature=[5333.33, 6500] K has 0 episode(s); needs at least 3  [spec/image_augmentation/rect_light_requirement/cell/7]
RESULT: coverage spec NOT met
```
