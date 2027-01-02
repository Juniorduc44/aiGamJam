# Glock frame · What changed and what fell short

**2 January 2027 · Experimental game art · Owner review**

[Latest matched comparisons](finish.md) · [Version and model credits](#plan-and-ai-attribution)

Both assembly modes now expose the original grip texture and the 19. The top and lower surfaces have a revised finish. The earlier screenshots below preserve the defects that prompted this work.

The owner supplied realistic references and said the frame below fell well short of the requested realism. Our earlier review gave too much weight to the disappearance of a rectangular grip border. The broad, flat top and the soft, almost featureless lower surfaces are easiest to see when the camera moves away from the side.

| Owner’s side view | From above | From below |
|:---:|:---:|:---:|
| ![Dark frame with three bars near the bottom of the grip](views/history/owner-side.webp) | ![Broad smooth top viewed from the opposite side](views/history/owner-top.webp) | ![Low angle showing the base, finger grooves and underside](views/history/owner-low.webp) |

These are the three original screenshots supplied with the review. The finger grooves and three bars resemble Trial 01. The images carry no build ID. The later **Frame 19** has a straighter grip marked 19. It remains the project’s minimum comparison standard. **No version has owner approval for crafted realism (R2).**

[See the Godot screenshots](#what-the-viewer-shows) · [Compare the shapes](#same-light-same-material) · [See the build history](#build-history) · [Inspect the assembly](#assembly-review) · [Reproduce the comparison](#reproduction)

## What the viewer shows

| Fitted frame in Godot | Same frame under alternate lighting |
|:---:|:---:|
| ![Frame 19 isolated in the running parts viewer](views/run-53277800773/part_04.png) | ![The fitted frame from a lower viewpoint with darker shadows](views/run-53277800773/alternate_04.png) |

In this earlier build, the pattern and 19 were visible in isolation. In the [archived assembly](views/run-53277800773/assembly.png), a rectangular panel covered the 19 and replaced much of the pattern with its own dots. The second shot above changes the angle, zoom and light together. The [new comparisons](finish.md) keep them fixed within each pair.

[Open all 88 Godot screenshots](studio-gallery.md) · [Jump to the framing fix](#framing-retest)

## Plan and AI attribution

**Plan** · ChatGPT Pro Max

| Version | Model or requested setting | What it produced |
|---|---|---|
| [G01.1 and G01.2](realism-assessment.md) | Exact model unrecorded | Original display shell and early grip finishes |
| [Trial 01, passes 1 and 2](trial-01.md) | Astra Extra High, requested by the owner | Continuous 19,000-triangle sculpt, then softer grain and a steadier highlight |
| [Frame 19, study passes 1–4](frame19.md) | Astra 6.3 Extra High, credited by the owner for the study procedure and iteration history | Blender study, textured master and portable export |
| [Frame 19, fitted release](https://github.com/Juniorduc44/aiGamJam/commit/7970ff8f0ede15db3d2dea2a502f298d5d6c31ae432f7b2d94212c1569db80c4) | OpenAI ChatGPT / Codex, exact setting unrecorded | Fitted the 16,400-triangle export in the Godot viewer |
| [Parts review 02 and follow-up](parts02.md) | Astra 6.3 Medium, according to the owner’s recollection | Optional revised assembly, motion preview and framing corrections |
| [Frame 19 · Grip fix](finish.md#grip-visibility) | OpenAI Codex, GPT-6 | Exposed the baked grip in both assemblies and added regression checks |
| [Frame 19 · First finish](finish.md#first-finish-and-grazing-reflections) | OpenAI Codex, GPT-6 | Defined the upper rim and heel. The low shot showed excessive glare |
| [Frame 19 · Revised finish](finish.md) | OpenAI Codex, GPT-6 | Softened reflections and captured fixed-camera comparisons in Godot |

The repository identifies the builds and their outputs. The earlier tools did not log the selected model or effort for each commit. Owner credits and requested settings are labeled accordingly.

ChatGPT / Codex wrote the art scripts, viewer integration, tests and this review. Godot produced the original studio screenshots. Blender Cycles produced the study renders and the new shape comparisons. See the [AI disclosure](../../ai-disclosures.md) and [visual quality criteria](../../quality/visual-realism.md).

## Same light, same material

Both columns use the actual game meshes with one gray material. Each row holds the camera, lighting and scale fixed. The top view shows the clearest change. The old surface reads as a flat bar. The replacement breaks up that plane, but the central strip and the base still look simplified. The grip pattern disappears in this test because the game file carries much of it in textures.

| [Trial 01](art/frame.glb) · 19,000 triangles | [Fitted Frame 19](art/frame19.glb) · 16,400 triangles |
|:---:|:---:|
| ![Trial 01 side in neutral light, finger grooves visible](views/history/trial-side.jpg) | ![Fitted side with a straighter grip and sharper transitions](views/history/fitted-side.jpg) |
| ![Trial 01 from above, showing a smooth flat top](views/history/trial-above.jpg) | ![Fitted frame from above, showing a raised outline around a flat strip](views/history/fitted-above.jpg) |
| ![Trial 01 from below, with a smooth rounded base](views/history/trial-below.jpg) | ![Fitted frame from below, with a more defined base and surface breaks](views/history/fitted-below.jpg) |

These are new Blender renders of historical files. They isolate form. The following images show the actual finishes under their original lighting.

## Build history

### 01 · The first finish change

| G01.1 · Initial finish | G01.2 · Darker grip |
|:---:|:---:|
| ![Original studio screenshot with a uniform gray finish](views/frame-before.png) | ![Same view after darkening the grip panel](views/frame.png) |

The shader separated the two finishes. The outline stayed the same and the grip still looked like a rectangular plate. The owner found the visible change insufficient. The [original self-assessment](realism-assessment.md) was superseded by the [comparison plan](realism-progress-plan.md).

### 02 · Trial 01 in Godot

| [Control](https://github.com/Juniorduc44/aiGamJam/commit/46df51da05a0e27f8be2021dcb7a206faf5e9ae012f330e577adce86d15130fb) | Rejected first pass | [Selected second pass](https://github.com/Juniorduc44/aiGamJam/commit/53ff121e9522140e897b6bbdded1bfc4ca32b94d0af693c00768068d01383a45) |
|:---:|:---:|:---:|
| ![Control side with a hard rectangular rim](views/trial-base/side.png) | ![First pass side with conspicuous bright flecks](views/astra01/first-side.png) | ![Selected side with softer grain](views/astra01/side.png) |
| ![Control oblique view of the raised panel](views/trial-base/angle.png) | ![First oblique view with coarse bright grain](views/astra01/first-angle.png) | ![Selected oblique view with a continuous grip surface](views/astra01/angle.png) |

The first sculpt removed the border but introduced bright flecks and a wavy highlight. The second pass subdued both. The clean replay reproduced the mesh and eight control and candidate images byte for byte. It reproduced the visual shortcomings too.

[Side overlay](views/astra01/side-overlay.png) · [Angle difference](views/astra01/angle-diff.png) · [Near view](views/astra01/near.png) · [Test record](trial-01.md) · [Replay procedure](frame-sop.md)

### 03 · Frame 19 in Blender

| 1 · Blockout | 2 · Sculpted surface |
|:---:|:---:|
| ![Blockout with straight edges and a squared opening](views/history/study-01.jpg) | ![Clay study with softer transitions and a plain grip](views/history/study-02.jpg) |
| **3 · First texture pass** | **4 · Corrected study** |
| ![Dark finish with raised grip cells and a pinched bottom corner](views/history/study-03.jpg) | ![Revised heel, corrected grooves and the 19 graphic](views/history/study-04.jpg) |

The blockout established the silhouette. The sculpt softened the transitions. The first textured version added a patterned grip but pinched the lower corners. Pass four rounded the heel, carried the grooves around the curve and closed two unintended gaps.

The original study used [side photo A](https://cdn11.bigcommerce.com/s-qw5zgu6e1i/images/stencil/1280x1280/products/10511/25549/8682-2__71884.1710271622.jpg?c=1) and [side photo B](https://cdn11.bigcommerce.com/s-qw5zgu6e1i/images/stencil/1280x1280/products/10511/25547/8682-3__28629.1710271509.jpg?c=1) for appearance. These links come from the study’s illustrated procedure. The photographs and the owner’s earlier tabletop reference remain outside this repository. Lighting and viewpoints differ.

### 04 · From the study to the viewer

| Portable export before fitting | [Fitted game asset](https://github.com/Juniorduc44/aiGamJam/commit/7970ff8f0ede15db3d2dea2a502f298d5d6c31ae432f7b2d94212c1569db80c4) |
|:---:|:---:|
| ![Baked portable study in the original Blender lighting](views/history/study-export.jpg) | ![Fitted mesh in the Blender review lighting](views/frame19/frame.jpg) |

The detailed Blender scene contained 228,760 triangles across 12 objects. Both portable versions use 16,400 triangles and two 2048 × 2048 texture maps. The fit preserved those maps and changed the silhouette to sit in the existing viewer. Fine texture looks flatter at shallow angles. The original assembly hid some of that detail behind separate panels.

Both images are Blender renders with different lighting. Use the gray pairs above to judge shape. The [fit record](frame19.md) documents the unchanged 41 surrounding pieces and the checks on the exported file.

## Assembly review

These Blender renders predate the [grip correction](finish.md#grip-visibility).

| Default preview | [Parts review 02](https://github.com/Juniorduc44/aiGamJam/commit/7a3d787a6cd7ca6d720b319f1598fb78bc8897726683e4573a10f6679322b37c) · optional |
|:---:|:---:|
| ![Default assembly with a plain front section and the older grip panel](views/frame19/assembly.jpg) | ![Review assembly with front accents and revised grip dots](views/parts02/assembly.jpg) |

The optional version adds front accents, changes the grip dots and corrects dark faces on rounded pieces. Both versions use the **same fitted frame**. The review also adds two cosmetic animations and a slow playback option. The default model remains unchanged. These Blender views omit the viewer’s text and interface.

| Earlier detail | Lighter trial | Restored detail |
|:---:|:---:|:---:|
| [Original board](views/parts02/base_side.png) | [Rejected pass](views/parts02/finalparts.jpg) | [Review board](views/parts02/candidate_side.png) |

![Three rows showing the original, lighter and restored details on the slide, sleeve and coil](views/parts02/close.jpg)

Read the close-ups **top to bottom** for the original, lighter trial and restored detail. We rejected the lighter version because the close-ups did not establish that it preserved detail. The final review totals 919,148 triangles across the scene, including hidden and repeated pieces. The [second light](views/parts02/second_light.jpg) still leaves the slide dark and several shapes visibly blocky. The [42-piece record](parts02.md) tracks the remaining work.

## Framing retest

The [first graphics run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53276835682) passed its automated checks. Looking at the screenshots exposed two problems. The swap extended below the window, and a tall piece crowded the controls. The [camera correction](https://github.com/Juniorduc44/aiGamJam/commit/1516324f0dc03af4c9d9c34a47fc65704cbec7ba29fb57b8331da5ffc46fffd2) made room for the gesture and backed away from tall pieces.

| Before · 5a4535d4 | [Retest · 1516324f](https://github.com/Juniorduc44/aiGamJam/actions/runs/53277800773) |
|:---:|:---:|
| ![Swap image clipped by the bottom of the window](views/history/initial-swap.png) | ![Swap fully visible inside the viewport](views/run-53277800773/swap.png) |
| ![Cover plate nearly fills the height and touches the toolbar](views/history/initial-alternate_16.png) | ![Cover plate with space above and below](views/run-53277800773/alternate_16.png) |

Both runs produced 88 images at 1280 × 720. We checked all 176 files against their manifests. Twenty alternate views and two motion captures changed. The other 66 files matched byte for byte. Both runs used Godot 4.8 and software OpenGL on virtual X11. They establish what the viewer displayed on that runner. Physical GPU performance and owner acceptance remain separate questions.

## Reproduction

Run from the experimental checkout. The viewer uses Godot 4.8. The comparison uses Blender 4.3.2 on CPU and writes to a new directory.

~~~bash
bash preview-glock.sh --frame
bash preview-glock.sh --motion
bash play.sh --test
out=$(mktemp -d)/views
blender -b --factory-startup -t 8 --python-exit-code 1 -P _tools/compare_frame_views.py -- "$out"
~~~

The [comparison script](../../_tools/compare_frame_views.py) renders six 1080 × 720 views. An initial framing test clipped the upper corners. We raised the camera for both tilted pairs and repeated the renders. ImageMagick found zero changed pixels across all six pairs on this machine. Blender writes different timestamps. The [history checksums](views/history/SHA256SUMS.txt) cover the new comparisons, study images, owner screenshots and two examples from the first run. The [Godot manifest](views/parts02/runtime.sha256) covers all 88 retest screenshots.

The three owner images are unchanged WebPs. The five study JPEGs are full-resolution conversions of the original Blender proofs. The prior Godot screenshots and assembly images remain in their original locations.

**Review decision** · Keep the optional parts build separate. The owner rejected the realism shown in the supplied screenshots. The [grip correction and finish review](finish.md) now show both assemblies and the isolated frame under fixed cameras and two lights. R2 approval is still open.

[Studio](CONTEXT.md) · [Branch overview](../../README.md) · [Visual comparison procedure](../../quality/visual-comparison.md)
