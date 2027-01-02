# Frame 19 · Grip and surface comparison

**2 January 2027 · Godot 4.8 · Experimental**

**Plan** · ChatGPT Pro Max · **Grip fix and both finish passes** · OpenAI Codex (GPT-6) · [All version credits](gallery.md#plan-and-ai-attribution)

Both assemblies now show the original grip pattern and the **19**. The default slide retains its earlier “17” study label. The separate panel is still selectable in the grid. The top rim has a narrower highlight. From below, the heel has a distinct inner edge and the strip of glare along the back is gone.

The cameras, zoom, lights and background match **within each pair**. Open a PNG for the full 1280 × 720 view. The game screenshots use the same 16,400-triangle mesh and both original 2048 × 2048 maps throughout.

| Before | After |
|:---:|:---:|
| **Assembly** | **Assembly** |
| ![Assembly before](views/finish/before/assembly.png) | ![Assembly after](views/finish/after/assembly.png) |
| **Upper surface** | **Upper surface** |
| ![Upper surface before](views/finish/before/high.png) | ![Upper surface after](views/finish/after/high.png) |
| **Underside and heel** | **Underside and heel** |
| ![Underside and heel before](views/finish/before/low.png) | ![Underside and heel after](views/finish/after/low.png) |
| **Grip texture** | **Grip texture** |
| ![Grip texture before](views/finish/before/side.png) | ![Grip texture after](views/finish/after/side.png) |

[Before build](https://github.com/Juniorduc44/aiGamJam/commit/c762fc2716db7470c5051691b2b8b8c1be697914db0667723995a78ffb3671d6) · [Revised build](https://github.com/Juniorduc44/aiGamJam/commit/24400250678c80b6b0f41912a5961f70c01cebcd031ec191ea7c66ac7486da74) · [Graphics run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53281215529) · [Other angles](#other-angles) · [Second light](#second-light) · [Verification](#verification)

### What still differs from the reference

The owner’s three earlier game screenshots guide the viewing directions. Their exact camera settings and build are unknown. The [reference photos and Blender study](gallery.md#build-history) informed the dark polymer and subdued highlights. The owner’s earlier screenshots show finger grooves that differ from the fitted Frame 19 silhouette. In the revised game asset the center of the top is still broad and smooth, and the grip pattern is more regular than in the photographic reference. The second light still puts the far side in deep shadow. This is a surface revision to a nonfunctional game prop. **R2 visual acceptance remains open.**

| Original side view | From above | From below |
|:---:|:---:|:---:|
| ![Owner’s earlier side screenshot](views/history/owner-side.webp) | ![Owner’s earlier upper screenshot](views/history/owner-top.webp) | ![Owner’s earlier lower screenshot](views/history/owner-low.webp) |
| ![Current side view](views/finish/after/side.png) | ![Current view from above](views/finish/after/high.png) | ![Current view from below](views/finish/after/low.png) |

## Review criteria

The [starting build](https://github.com/Juniorduc44/aiGamJam/commit/e1b9756a18f02848436e784773e27f610179a901259a0cbc5f3df0e82b4966db) drew two separate grip plates over the fitted texture. The upper face and lower edge lost definition when tilted. Keep the original baked pattern and the 19 visible at normal inspection distance. Retain the panel as a separate selectable study in the grid. Both assembled previews must survive selection, animation and reassembly without covering the grip again.

| Area | Test before retaining the edit |
|---|---|
| Grip | The plate boundary disappears and the underlying pattern and 19 read in both assemblies. Confirm separate selection, grid and return. |
| Upper surface | A narrow edge highlight and darker transition separate the rim from the broad top plane without glitter or a luminous outline. |
| Lower surface | The heel, lower edge and guard show a clean break between matte planes and rounded highlights when viewed from below. |
| Regression | Keep the silhouette, pivot, UVs and two 2048 textures. Compare the isolated slide as an unchanged control. No wider parts revision. |

The [capture runner](game/finish_capture.gd) fixes yaw, pitch, zoom and elevation per view at 1280 × 720 with 4× MSAA. Both light setups use the studio lamps. The second rotates them by 1.2 radians without moving the camera. Godot 4.8 renders both assembly modes, five isolated angles under both lights and a slide control. [Graphics workflow](../../.github/workflows/inspection.yml).

## Grip visibility

The [baseline run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53280037016) produced 15 verified views. Both assemblies showed the legacy rectangle. The [new regression test](game/check.gd) failed on both original modes before the edit.

The [viewer](game/studio.gd) now treats the legacy plate and its dots as a separate sample. They appear on selection or when clear of the frame during dispersal. They withdraw before returning to the assembly. Both previews keep the fitted grip, including during the cosmetic motion clips. The two repeated selection and return cycles, 30/60/144 Hz motion checks and full headless suite passed. The [current checksums](finish.sha256) pin the revised visibility code and the unchanged capture cameras. The archived [Trial 01 manifest](trial.sha256) remains intact for its original checkout.

### Grip only · Before and after

| Original assembly | Panel corrected |
|:---:|:---:|
| ![Default assembly with the rectangular overlay](views/finish/before/assembly.png) | ![Default assembly with the 19 and molded texture visible](views/finish/grip/assembly.png) |
| ![Motion preview under the alternate light before the fix](views/finish/before/motion-alt.png) | ![Motion preview with the grip exposed in the same light](views/finish/grip/motion-alt.png) |

[Default under alternate lighting, before](views/finish/before/assembly-alt.png) · [After](views/finish/grip/assembly-alt.png) · [Motion in studio lighting, before](views/finish/before/motion.png) · [After](views/finish/grip/motion.png)

The [grip revision](https://github.com/Juniorduc44/aiGamJam/commit/f7971bd0ef705826de79096430b56cf50cef9df15dd657a952f99e6f7c959c72) passed the [graphical run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53280321929). The 19 and grip texture are visible in all four assembly views. Comparing the [original hashes](views/finish/before/manifest.txt) with the [grip run](views/finish/grip/manifest.txt) shows that only these four images changed. The ten isolated frame views and slide control are byte-identical, so the archive stores those once under the original run.

## Upper and lower finish

The [surface shader](game/frame_finish.gdshader) uses the original baked pigment and normal textures. A satin center, darker transition and narrower highlight along the raised lip separate the planes on top. The underside receives a softer edge roll, and the inset at the base gets a matte finish. Fine detail fades with distance. The shading follows the object as it rotates. This revision changes the rendered finish only. The 16,400-triangle display mesh, UVs, textures, scale and pivot are unchanged.

The [loader](game/model.gd) binds the original maps to the visible surface. The active material test rejects a deliberately missing normal map in both modes. The headless suite passed and the camera log matched the pre-edit run.

### First finish and grazing reflections

The [first finish](https://github.com/Juniorduc44/aiGamJam/commit/6078fdacce05be9fb5bd9f38ceec2f97dbefd8e46aaf381f7c65835d9ed1b10b) passed the [graphics run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53280714300). All 15 [matched views](views/finish/first/manifest.txt) and 88 studio captures passed file and render checks. The isolated slide matched the baseline. Among the 88 studio images, only the two views of Frame 19, assembly, grid, kick and swap changed.

| [Upper edge](views/finish/first/high.png) | [Heel and back](views/finish/first/low.png) |
|:---:|:---:|
| ![First pass with a narrow rim above a satin center](views/finish/first/high.png) | ![White reflection obscuring a strip of detail above the heel](views/finish/first/low.png) |

The upper rim and heel read more clearly, but the low camera caught a strip of white glare on the back. The [side view](views/finish/first/side.png) also showed bright dots across the grip. [Turning the lamps](views/finish/first/low-alt.png) moved the glare. We rejected this level of shine. The next pass broadens the reflection at shallow viewing angles while keeping the same lamps, normal map and narrow rim highlight.

### Revised finish

The second pass softens reflections at grazing angles. In the same low shot, the area above 97% grayscale intensity fell from 6,004 pixels in the baseline to 5,350 in the first pass and zero in the revision. The blue reflection is still visible, with more grip detail inside it. This check measures glare only. The lights stayed fixed throughout the comparison.

| First finish | Revised finish |
|:---:|:---:|
| ![First finish with white clipping along the back](views/finish/first/low.png) | ![Second finish with the dark texture visible below the highlight](views/finish/after/low.png) |

## Other angles

| Before | After |
|:---:|:---:|
| **Motion preview at rest** | **Motion preview at rest** |
| ![Motion preview at rest before](views/finish/before/motion.png) | ![Motion preview at rest after](views/finish/after/motion.png) |
| **Reverse upper view** | **Reverse upper view** |
| ![Reverse upper view before](views/finish/before/top.png) | ![Reverse upper view after](views/finish/after/top.png) |
| **Reverse lower view** | **Reverse lower view** |
| ![Reverse lower view before](views/finish/before/lower.png) | ![Reverse lower view after](views/finish/after/lower.png) |

## Second light

Only the lamp direction changes from the first setup. The cameras repeat their original positions.

| Before | After |
|:---:|:---:|
| **Assembly** | **Assembly** |
| ![Assembly before under the second light](views/finish/before/assembly-alt.png) | ![Assembly after under the second light](views/finish/after/assembly-alt.png) |
| **Upper surface** | **Upper surface** |
| ![Upper surface before under the second light](views/finish/before/high-alt.png) | ![Upper surface after under the second light](views/finish/after/high-alt.png) |
| **Underside and heel** | **Underside and heel** |
| ![Underside and heel before under the second light](views/finish/before/low-alt.png) | ![Underside and heel after under the second light](views/finish/after/low-alt.png) |
| **Grip texture** | **Grip texture** |
| ![Grip texture before under the second light](views/finish/before/side-alt.png) | ![Grip texture after under the second light](views/finish/after/side-alt.png) |
| **Motion preview at rest** | **Motion preview at rest** |
| ![Motion preview at rest before under the second light](views/finish/before/motion-alt.png) | ![Motion preview at rest after under the second light](views/finish/after/motion-alt.png) |
| **Reverse upper view** | **Reverse upper view** |
| ![Reverse upper view before under the second light](views/finish/before/top-alt.png) | ![Reverse upper view after under the second light](views/finish/after/top-alt.png) |
| **Reverse lower view** | **Reverse lower view** |
| ![Reverse lower view before under the second light](views/finish/before/lower-alt.png) | ![Reverse lower view after under the second light](views/finish/after/lower-alt.png) |

## Verification

The [baseline](views/finish/before/manifest.txt) and [final manifest](views/finish/after/manifest.txt) each contain 15 original Godot PNGs. All 14 shots containing Frame 19 changed. The slide control matched byte for byte. These two images give a check on framing, lighting and unrelated materials.

| Before | After |
|:---:|:---:|
| **Isolated slide** | **Isolated slide** |
| ![Isolated slide before](views/finish/before/control.png) | ![Isolated slide after](views/finish/after/control.png) |

The four comparisons below use ImageMagick with a 50/50 blend and an unamplified absolute RGB difference. Black regions in a difference image are unchanged. [Comparison checksums](views/finish/comparison/manifest.txt).

| Area | Overlay | Difference |
|---|---|---|
| Assembly | [50/50](views/finish/comparison/assembly-overlay.png) | [Absolute](views/finish/comparison/assembly-difference.png) |
| Upper surface | [50/50](views/finish/comparison/high-overlay.png) | [Absolute](views/finish/comparison/high-difference.png) |
| Underside and heel | [50/50](views/finish/comparison/low-overlay.png) | [Absolute](views/finish/comparison/low-difference.png) |
| Grip texture | [50/50](views/finish/comparison/side-overlay.png) | [Absolute](views/finish/comparison/side-difference.png) |

### Studio regression

The full 88-image run passed with zero reported test failures. The [final studio manifest](views/finish/studio/manifest.txt) matches the [archived gallery](studio-gallery.md) byte for byte on 82 images. Only these six changed. The control for each of the other 41 parts matched in both views.

| Studio view | Original | Revised |
|---|---|---|
| Assembly | [Before](views/run-53277800773/assembly.png) | [After](views/finish/studio/assembly.png) |
| Selection grid | [Before](views/run-53277800773/grid.png) | [After](views/finish/studio/grid.png) |
| Frame | [Before](views/run-53277800773/part_04.png) | [After](views/finish/studio/part_04.png) |
| Frame under the second light | [Before](views/run-53277800773/alternate_04.png) | [After](views/finish/studio/alternate_04.png) |
| Kick | [Before](views/run-53277800773/kick.png) | [After](views/finish/studio/kick.png) |
| Swap | [Before](views/run-53277800773/swap.png) | [After](views/finish/studio/swap.png) |

### Reproduce the captures

The [graphics workflow](../../.github/workflows/inspection.yml) used Godot 4.8, virtual X11, OpenGL compatibility and Mesa llvmpipe. Run the following from the experimental root with Godot 4.8 on PATH and an X11 display. Leave the output folder empty before capture. The same script is present on the baseline and revised builds. All screenshots were captured by the viewer with the HUD hidden for the comparison and enabled for the studio regression.

~~~bash
bash play.sh --test
export FINISH_OUT="$(mktemp -d)"
export LIBGL_ALWAYS_SOFTWARE=1
godot --disable-render-loop --display-driver x11 --rendering-driver opengl3 \
  --audio-driver Dummy --fixed-fps 60 --path experiments/inspection/game \
  --script res://finish_capture.gd
(cd "$FINISH_OUT" && sha256sum *.png)
~~~

Use the current gallery checkout to validate the published files.

~~~bash
sha256sum -c experiments/inspection/finish.sha256
for stage in before after comparison; do
  (cd "experiments/inspection/views/finish/$stage" && sha256sum -c manifest.txt)
done
~~~

The archived renders document the software renderer. A physical GPU may produce different pixels. Frame rate and interactive performance on the target device were not measured. See the [comparison procedure](../../quality/visual-comparison.md) and [inspection controls](CONTEXT.md).
