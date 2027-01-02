# Asset build sheet · VR 0.3

Use [visual gates](visual-realism.md) and [comparison procedure](visual-comparison.md) for assessment. Start each asset with one small card using the checklist below. These are experimental Linux desktop targets. Confirm export platform and remeasure before promising Windows or browser performance.

## Build
- Use metres, Y up and +Z character forward in Godot. Put the character root at ground level between the feet. Pivot moving pieces around their joint or parent anchor. Set the import scale to 1. Verify the result against a metre grid in Godot.
- Name sources and GLBs in lower snake case. Keep rig node names stable across revisions. Store the editable source beside its exported glTF 2.0 binary. Record generation command, tool version, provenance, license and changes. Reopen in a clean checkout.
- Count rendered triangles including repeated parts per visible instance. Start with the budgets below. Smaller counts are fine. Document overages explicitly. Never use a complete exploded inspection model as a crowd prop by default.

| Category | LOD0 target | Largest texture edge | Initial LOD1 / LOD2 ceilings |
|---|---|---|---|
| First-person prop | 10–30k | 2048 | 15k / 5k in world |
| Infected | 10–25k | 1024 | 10k / 3k |
| Common prop | under 5k | 512 | 2k / 500 |

- Prefer shared materials and simple collision. Keep damage regions separate from a locomotion capsule. For a moving character, check feet, shoulder and knee transitions, body-region tracking, reaction recovery, clipping and idle. Inspect LOD transitions at the shipping camera before selecting distances. Log actual texture memory, material count and frame times when profiling.
- At 10 m with the gameplay camera, use a silhouette-only view and ask a reviewer to identify the actor and facing direction. Require both correct. At the nearest ordinary gameplay distance, reject visible gaps and distracting faceting during a full orbit. Check a hit, recovery and a moving approach in the actual game scene.
- For a proposed 60 FPS target, warm up for 10 seconds, record 60 seconds with 20 active infected at 1280×720, and report hardware, build, renderer, camera path, settings and 95th percentile frame time. Pass the trial at or below 16.67 ms. Recheck at the selected shipping resolution. A software-rendered lab capture cannot pass this gate.

## Style direction for the worker trial
Grounded, worn industrial workwear. Make the role legible through silhouette, an interrupted orange vest, narrow reflective strips and an off-balance stance. Keep the desaturated teal shirt, dark slate trousers and boots distinct. Reserve warm pale accents for tape and eyes. Suggested swatches are #3b565a, #bc592a, #cec799, #35404a and #302e2c. Use dull cloth and modest surface variation. Review under neutral and game lighting. These are working art choices for this actor, subject to owner review. [Front](../experiments/blood-zombie/screenshots/worker.png) and [side](../experiments/blood-zombie/screenshots/oblique.png) are internal design examples. Independent reference photography remains open.

## Copy this card per asset
- [ ] State role, intended camera, target tier and reference rights.
- [ ] Confirm source, GLB scale, orientation, pivot and rig names.
- [ ] Record triangle, texture, material, collision and LOD checks.
- [ ] Preserve matching baseline, candidate, overlay and second view.
- [ ] Verify silhouette, motion, hit/recovery and gameplay scene.
- [ ] Record device performance, remaining defects and owner decision.

[First completed trial card](../experiments/blood-zombie/worker.md) · [AI disclosures](../ai-disclosures.md)
