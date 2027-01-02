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

## Iteration record · F1

[ad9386b](https://github.com/Juniorduc44/aiGamJam/commit/ad9386bfe69f4a684681fe74d701440a7dd9fd023d8226f3adc3831ea87d18b8) is the working baseline and rollback point. The original [top](views/finish/after/high.png) has a single value across much of the panel. Aim for a visible change of plane inside the border, a soft central highlight and fine molded grain. Keep the same outline. Use the same project reference and locked camera settings as S1. Restrict this treatment to the optional preview. Keep the old finish accessible in the normal viewer. No physical specifications or changes to the model.

Protect all 13 fixed default images, including the control. Inspect the candidate from above, below and the reverse under both lights. Require both pairs of upper views to change and the low, lower and side views to match the previous frame exactly. Check the original baked maps, grip and heel independently. Keep the 16,400-triangle frame budget. The same shader source must reopen on both viewer paths.

### S1 evidence

[Source](https://github.com/Juniorduc44/aiGamJam/commit/9ef8eb330e44a90a786ade6cfa10fc34aee4d958e990e3e59597ca80cb359f33) · [Godot graphics run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53315541395) · [Studio hashes](views/review03/s1/studio.txt) · [Fixed hashes](views/review03/s1/fixed.txt)

| Before | S1 · Optional satin material |
|:---:|:---:|
| ![Original side finish](views/run-53277800773/part_00.png) | ![Revised side finish](views/review03/s1/part_00.png) |
| ![Side detail disappears in the second light](views/run-53277800773/alternate_00.png) | ![Grooves stay dark against a graphite side](views/review03/s1/alternate_00.png) |
| ![Assembly under the second light](views/finish/after/motion-alt.png) | ![Assembly under matching light](views/review03/s1/motion-alt.png) |
| ![Assembly in studio light](views/finish/after/motion.png) | ![Assembly with the optional finish](views/review03/s1/motion.png) |

[Equal blend](views/review03/s1/overlay.png) · [Absolute difference](views/review03/s1/difference.png)

Self-review · The broad side is lighter and the front and rear grooves are visible under the second light. The top edge is quite bright at this angle. The label remains readable. The shader approximates a studio reflection with a small additive term. Review under other environments before using it in a game. Keep this pass optional. The fresh Godot run changed only the six relevant studio views and two motion assemblies. All 95 protected views were byte-identical. The archived baseline used as a fake candidate correctly failed the required-change test.

[Cached rerun](https://github.com/Juniorduc44/aiGamJam/actions/runs/53315731096) · All 103 P1 images matched S1 byte for byte, including the grid and both motion samples. Both interaction suites passed. During F1 setup the dry run initially tried to read a headless texture when only CROWN_OUT was set. The corrected script checks all 25 views without requesting pixels in headless mode.

## Iteration record · C1

[ee5c57e](https://github.com/Juniorduc44/aiGamJam/commit/ee5c57e49defccf52237cde306b67baf52304daa30ba639145c1287d207b38ff) · Six abstract display miniatures in the optional grid share the same box or bent strip. Their [original pictures and names](parts02.md#piece-ledger) are the design reference, with no mechanical accuracy target. Each is an isolated artistic study. Keep their names, home transforms, scale convention, child counts and total source triangle count. No moving interfaces or gameplay behavior. Use the same 1280 × 720 Godot harness as S1 and retain the original detail at each corner. Require visible change in both angles for each study, with no changes to the assembly, motion, Frame 19 or the other 36 isolated pieces relative to F1. The grid may change.

| Gallery cell | Visual defect | Intended correction |
|---|---|---|
| 28 | Bright white strip | Broader satin reflection and tapered end |
| 35 | Three rectangular masses | Sloping shoulders around a darker center |
| 36 | Two stacked boxes | Slanted overlapping silhouettes and a charcoal finish |
| 37 | Flat reflection overwhelms the side | Softer blue-gray facets with a rounded accent |
| 39 | Duplicated shape and white glare | Low curved silhouette and brushed graphite |
| 40 | Uniform block | Swept contrasting cap over a tapered dark base |

Review both projections separately. Reject cropped outlines, loss of labels, conspicuous gaps and unintended changes to surrounding pieces. These original miniatures remain abstract representations.

### F1 rejection and F2 correction target

The [first run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53316048230) produced all 113 images. The [top](views/review03/f1/high.png) gained a more defined center. Four low and lower views were identical. The [side](views/review03/f1/side.png) and its alternate each changed one pixel at (439,73) where the upper bevel met the silhouette. ImageMagick AE returned 1 on both pairs. [Manifest](views/review03/f1/manifest.txt). The strict comparison rejected this candidate.

F2 uses the same baseline, target, rights, lighting and checks as F1. Limit the extra roughness and shading to the upward face and fade the detail at grazing angles. Reduce the bright grain visible in the F1 close crop. Keep the original zero-pixel tolerance. Compare C1 against F1 separately for all non-frame grid cells and use S1 as the motion control.
