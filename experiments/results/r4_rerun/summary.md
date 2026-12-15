# Round r4_rerun

- Finished: 2026-12-15 14:27:28
- Git: 6494a3b, branch try-isaacsim6
- Record config: course defaults (reused dataset toy_blocks_r4_evalaligned_merged)
- Dataset: Nahathaiwong/toy_blocks_r4_evalaligned_merged: episodes=102 frames=247350 fps=60 hours=1.15
- Policy: act --policy.chunk_size=100 --policy.n_action_steps=100, 80000 steps, batch 8; checkpoint outputs/train/r4_evalaligned_merged_act/checkpoints/last/pretrained_model
- W&B: https://wandb.ai/nahathaiw-sigma/toy_blocks_group7/runs/wvr0v6q3
- Policy reused from round r4_evalaligned_merged (no training in this round)
- Action horizon at rollout: as trained
- Rollout: 50 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 14/50 = 28.0%**

## Verification (dataset vs. spec)
```
