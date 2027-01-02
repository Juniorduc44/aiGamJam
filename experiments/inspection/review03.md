# Inspection review 03

2 January 2027 · experimental · OpenAI Codex (GPT-6) · ChatGPT Pro Max

## Iteration record · S1

Owner review remains open. [6cf5316](https://github.com/Juniorduc44/aiGamJam/commit/6cf53164d344a54521726c768c4ac1e6a7d2b67963d164969771cd7b75d04583) is the comparison and rollback point. Keep the default viewer available throughout. The editable Godot scripts in [game](game) are the runtime source. No export conversion or new external artwork is required. Use the project's original nonfunctional art and stored screenshots for comparison. The [earlier reference board](gallery.md#build-history) informs appearance only. The reference cameras are unknown.

The [upper and lower views](finish.md) show a broad upper panel and a distinct heel. Keep the heel, 19, stipple, silhouette, maps, camera and motion. In the optional assembly the dark slide loses most of its side detail under [the second light](views/run-53277800773/alternate_00.png). S1 targets this finish alone. Aim for a visible separation between the dark side and grooves, with a continuous satin highlight and readable lettering under both lights. Reject washed out edges or a change in the frame. Keep the 919,148 triangle ceiling and all 42 selections. Use the unchanged local art coordinates, Y up, and existing pivots.

| Check | Required evidence |
|---|---|
| Slide and assembly | Both isolated slide views and both matched motion assembly views must change. Inspect label, edge and contrast at 1280 × 720. |
| Protected properties | Identical PNG hashes in the other 82 isolated views, ten Frame 19 angles, default assembly pair and control on the same renderer. Keep both original maps. |
| Motion | Verify selection, grid, interrupt, return and playback at 30, 60 and 144 Hz. Check the kick and swap images. |
| Delivery | Reopen the scripts in separate Godot 4.8 processes. Run the full headless suite and the software X11 capture. Physical GPU timing and owner acceptance remain separate. |

## Queue

1. Compare S1 with [the original 42-piece review](parts02.md#piece-ledger) and [the corrected assembly](finish.md). Retain rejected examples.
2. Use the same check on a focused frame material pass. Preserve the fitted mesh and limit changes to the requested surfaces.
3. Review the component ledger under both lights. Separate visible art gaps from rendering and performance defects. Keep inspection detail when optimizing.
4. Exercise the optional motion clips and profile assembly, grid and selection. Keep gameplay integration separate from the inspection experiment.

Use [asset refinement](../../quality/asset-refinement.md), [the iteration template](../../_templates/asset-iteration.md) and [comparison rules](../../quality/visual-comparison.md) for each pass.

## Iteration record · P1

[9ef8eb3](https://github.com/Juniorduc44/aiGamJam/commit/9ef8eb330e44a90a786ade6cfa10fc34aee4d958e990e3e59597ca80cb359f33) is the rollback point for a script-only optimization. The viewer rebuilds the layout for all 42 cards every idle tick. Avoid that work. Target at least half the original median script cost for stationary assembly, grid and isolation without altering the render, mesh, controls or animation. Verify all 103 captures against S1. Exercise moving cameras and return after both clips. Run [the profiler](game/profile_studio.gd) headless on both versions with Godot 4.8. Each mode uses one warm-up batch, then ten batches of 300 simulated ticks at 60 Hz. These timings cover the studio and motion scripts only.

| Script time in microseconds per tick | Original | Cached |
|---|---:|---:|
| Assembly at rest | 45.46 | 0.98 |
| Continuous orbit | 50.27 | 51.85 |
| Grid at rest | 98.79 | 0.79 |
| Selection at rest | 58.16 | 0.65 |

Run `godot --headless --path experiments/inspection/game --script res://profile_studio.gd`. For the original, use the same profiling script in a clean checkout of S1. The stationary cases cleared the target. Continuous orbit still recalculates positions. These figures describe one CPU run. They do not measure graphics performance. The regression now checks both static and moving ticks through the production update path.
