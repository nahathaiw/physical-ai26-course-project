# Round r3_evalaligned_diffusion

- Finished: 2026-12-15 14:51:57
- Git: b63ab4b, branch try-isaacsim6
- Record config: course defaults (reused dataset toy_blocks_r2_evalaligned)
- Dataset: Nahathaiwong/toy_blocks_r2_evalaligned: episodes=73 frames=177025 fps=60 hours=0.82
- Policy: diffusion , 80000 steps, batch 8; checkpoint outputs/train/r3_evalaligned_diffusion_diffusion/checkpoints/last/pretrained_model
- W&B: https://wandb.ai/nahathaiw-sigma/toy_blocks_group7/runs/0r8h75j0
- Action horizon at rollout: as trained
- Rollout: 50 episodes, seed 42, eval/toy_blocks_collection_eval.py: **success 1/50 = 2.0%**

## Verification (dataset vs. spec)
```
