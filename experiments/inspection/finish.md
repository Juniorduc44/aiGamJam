# Frame 19 · Grip and surface review

**2 January 2027 · Experimental game art · R2 target**
[Version credits](gallery.md#plan-and-ai-attribution) · [Comparison rules](../../quality/visual-comparison.md)

The [starting build](https://github.com/Juniorduc44/aiGamJam/commit/e1b9756a18f02848436e784773e27f610179a901259a0cbc5f3df0e82b4966db) draws two separate grip plates over the fitted texture. The upper face and lower edge lose definition when tilted. Keep the original baked pattern and the 19 visible at normal inspection distance. Retain the panel as a separate selectable study in the grid. Both assembled previews must survive selection, animation and reassembly without covering the grip again.

Use the owner's [side](views/history/owner-side.webp), [top](views/history/owner-top.webp) and [low](views/history/owner-low.webp) images to choose review directions. The [earlier visual reference](gallery.md#build-history) guides the dark polymer finish and edge highlights. Original camera settings are unknown. Match the old and revised game views to each other. This is a nonfunctional display prop.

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

### First finish · Grazing reflections

The [first finish](https://github.com/Juniorduc44/aiGamJam/commit/6078fdacce05be9fb5bd9f38ceec2f97dbefd8e46aaf381f7c65835d9ed1b10b) passed the [graphics run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53280714300). All 15 [matched views](views/finish/first/manifest.txt) and 88 studio captures passed file and render checks. The isolated slide matched the baseline. Among the 88 studio images, only the two views of Frame 19, assembly, grid, kick and swap changed.

| [Upper edge](views/finish/first/high.png) | [Heel and back](views/finish/first/low.png) |
|:---:|:---:|
| ![First pass with a narrow rim above a satin center](views/finish/first/high.png) | ![White reflection obscuring a strip of detail above the heel](views/finish/first/low.png) |

The upper rim and heel read more clearly, but the low camera caught a strip of white glare on the back. The [side view](views/finish/first/side.png) also showed bright dots across the grip. [Turning the lamps](views/finish/first/low-alt.png) moved the glare. We rejected this level of shine. The next pass broadens the reflection at shallow viewing angles while keeping the same lamps, normal map and narrow rim highlight.
