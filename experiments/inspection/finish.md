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
