# Glock parts studio · G01

**2 January 2027 · [Frame 19 before and after](finish.md)** · Both assemblies show the fitted grip. Compare the top and underside in both light setups. [Version and model credits](gallery.md#plan-and-ai-attribution).

**Earlier review** · The owner rejected the realism shown in the three supplied screenshots. The later Frame 19 is the comparison baseline. It has no R2 approval. The optional parts preview passed the virtual display retest and remains separate from the default.

Open the [frame history and owner review](gallery.md) or browse the [earlier 88 Godot screenshots](studio-gallery.md). Use `bash preview-glock.sh --frame` for the fitted frame and `bash preview-glock.sh --motion` for the review build. [Controls and 42-piece record](parts02.md).

Run `bash preview-glock.sh` or `bash play.sh --glock` from the experimental root. The default launcher continues to open the character lab.

## Frame 19 · Default preview

Run `bash preview-glock.sh --frame` to start with **Frame** alone, or `bash preview-glock.sh` to see the fit in the assembly. Drag to orbit and scroll to zoom. Press Space twice to return from isolation through the grid to the assembly. The separate grip panels are available in the grid and no longer cover the assembled frame. The existing slide still carries the study label for 17.

[Fit procedure and checks](frame19.md) · [Fitted GLB](art/frame19.glb) · [Original assembly in Blender](views/frame19/assembly.jpg)

![Fitted display mesh rendered in Blender with studio lighting](views/frame19/frame.jpg)

## Trial 01 · Archived comparison

The comparison below shows the earlier 19,000-triangle study. Its locked Godot images predate the active fitted asset.

![Original on left, revised frame on right. Same camera and light.](views/astra01/comparison.jpg)

[Rebuild SOP](frame-sop.md) · [Full views, overlays and test results](trial-01.md) · [Original assignment](astra-frame.md)

### G01.3 — Historical visual progress plan

Owner feedback: the last two iterations show insufficient visible progress. [Progressive comparison plan](realism-progress-plan.md) defines frozen captures, version overlays and reference appearance boards. Trial 01 above implements the frame comparison.

### G01.2 — Historical frame study

![G01.1 historical capture: studio dispersing all 42 pieces and returning to assembled view](views/disperse.gif)

Choose **Frame** from the menu, then scroll to zoom and drag to rotate. The [visual realism standard](../../quality/visual-realism.md) defines cumulative R0–R4 gates. This frame is historically assessed as **R2 candidate**, not accepted under the new standard. The revised finish has filtered polymer grain, a darker tactile zone and controlled highlights. Other 41 part definitions and frame geometry are unchanged. [Assessment and before/after evidence](realism-assessment.md). The GIF above is the prior G01.1 animation; screenshots below show G01.2.

![Isolated frame](views/frame.png)

![Oblique frame inspection](views/frame-oblique.png)

[Previous finish](views/frame-before.png) · [Opposite side](views/frame-opposite.png) · [Closer view](views/frame-close.png)

![Assembled study](views/assembled.png)

Click **Disperse all** or press Space. The 42 pieces move into individually scaled cells. Select a cell or choose a name from the menu. Drag to orbit, scroll to zoom, use the arrow keys to cycle and R to reset. **All pieces** returns from isolation to the grid. **Reassemble** returns to the assembled view. Escape backs out or exits. F8 writes a local JSON snapshot to the root logs folder.

![Dispersed pieces](views/spread.png)
![Individual slide](views/detail.png)

## Scope and evidence

Original procedural display art based on the supplied photo and exploded diagram. The prior private range GLB was unavailable. No third-party model or maintenance material is embedded. The [mesh generator](game/model.gd) creates a beveled silhouette, raised texture instances, controls and decorative parts. Some internals are simplified stand-ins sharing a hidden display origin. Part groupings, positions and proportions are artistic. The viewer has no firing logic or mechanical simulation.

Trial 01 used a [generated display shell](art/frame.glb) built from [source](art/frame.py). That build reported 702,788 triangles (previously 761,788) summed across all model meshes with repeated instances counted. This includes hidden display meshes and excludes UI and lettering. The original GLB count is unknown. Use this as a close-up inspection experiment. The model still needs material and silhouette refinement and a lower-detail gameplay version.

[Blood source](blood/main.blood) specifies the reversible spread curve. The [viewer](game/studio.gd) interpolates an offline [lookup table](game/motion.txt). The reference values were generated independently with integer arithmetic and verified against Blood 0.0.30 using all 101 samples and a monotonicity/symmetry test. Run `bash experiments/inspection/verify.sh` with Python 3 and Blood 0.0.30 installed, optionally setting BLOOD_BIN. Native Blood linking remains unverified. Godot handles geometry, materials, interaction and drawing.

Run `bash play.sh --test` to include [viewer checks](game/check.gd). Verified 42 selection transitions, the isolated visibility of each piece, motion data and return to assembled state. Historical Trial 01 screenshots were captured from Godot on X11 software OpenGL. An injected F8 press in a disposable copy produced a root log with 42 entries and the requested selection. Local GPU performance and owner visual acceptance remain open.

[Start here](../../START_HERE.md) · [Turnover](../../turnover/current.md)

[Frame-only trial and reproducibility requirements](astra-frame.md)
