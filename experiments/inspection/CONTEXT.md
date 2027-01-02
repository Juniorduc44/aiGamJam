# Glock parts studio · G01

Run `bash preview-glock.sh` or `bash play.sh --glock` from the experimental root. The default launcher continues to open the character lab.

## Trial 01 · Frame comparison

Run `bash preview-glock.sh`, then choose **Frame** from the menu. In the assembled view separate panels cover much of the new finish. This study changes only the isolated display frame. R2 awaits owner review.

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

Trial 01 loads a [generated display shell](art/frame.glb) built from [source](art/frame.py). Godot 4.8 reports 702,788 triangles (previously 761,788) summed across all model meshes with repeated instances counted. This includes hidden display meshes and excludes UI and lettering. The original GLB count is unknown. Use this as a close-up inspection experiment. The model still needs material and silhouette refinement and a lower-detail gameplay version.

[Blood source](blood/main.blood) specifies the reversible spread curve. The [viewer](game/studio.gd) interpolates an offline [lookup table](game/motion.txt). The reference values were generated independently with integer arithmetic and verified against Blood 0.0.30 using all 101 samples and a monotonicity/symmetry test. Run `bash experiments/inspection/verify.sh` with Python 3 and Blood 0.0.30 installed, optionally setting BLOOD_BIN. Native Blood linking remains unverified. Godot handles geometry, materials, interaction and drawing.

Run `bash play.sh --test` to include [viewer checks](game/check.gd). Verified 42 selection transitions, the isolated visibility of each piece, motion data and return to assembled state. Screenshots were captured from Godot on X11 software OpenGL. An injected F8 press in a disposable copy produced a root log with 42 entries and the requested selection. Local GPU performance and owner visual acceptance remain open.

[Start here](../../START_HERE.md) · [Turnover](../../turnover/current.md)

[Frame-only trial and reproducibility requirements](astra-frame.md)
