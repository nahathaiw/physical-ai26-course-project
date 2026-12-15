# Round r2_h25

- Finished: 2026-12-15 15:02:14
- Git: 247532a, branch try-isaacsim6
- Record config: course defaults (reused dataset toy_blocks_r2_evalaligned)
- Dataset: Nahathaiwong/toy_blocks_r2_evalaligned: episodes=73 frames=177025 fps=60 hours=0.82
- Policy: act --policy.chunk_size=100 --policy.n_action_steps=100, 80000 steps, batch 8; checkpoint outputs/train/r2_evalaligned_act/checkpoints/last/pretrained_model
- W&B: https://wandb.ai/nahathaiw-sigma/toy_blocks_group7/runs/9753brdg
- Policy reused from round r2_evalaligned (no training in this round)
- Action horizon at rollout: 25
- Rollout: 50 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 0/50 = 0.0%**

## Verification (dataset vs. spec)
```
