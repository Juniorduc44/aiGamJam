# Glock parts studio · G01

Run `bash preview-glock.sh` or `bash play.sh --glock` from the experimental root. The default launcher continues to open the character lab.

### G01.1 — Frame study

![Studio dispersing all 42 pieces and returning to the assembled view](views/disperse.gif)

Choose **Frame** from the menu, then scroll to zoom and drag to rotate. The revised exterior has continuous finger contours, a rounded guard, softer transitions at the rear and a fine polymer surface. The other 41 pieces retain their original definitions. This is a visual game prop with a solid display shell.

![Isolated frame](views/frame.png)

![Assembled study](views/assembled.png)

Click **Disperse all** or press Space. The 42 pieces move into individually scaled cells. Select a cell or choose a name from the menu. Drag to orbit, scroll to zoom, use the arrow keys to cycle and R to reset. **All pieces** returns from isolation to the grid. **Reassemble** returns to the assembled view. Escape backs out or exits. F8 writes a local JSON snapshot to the root logs folder.

![Dispersed pieces](views/spread.png)
![Individual slide](views/detail.png)

## Scope and evidence

Original procedural display art based on the supplied photo and exploded diagram. The prior private range GLB was unavailable. No third-party model or maintenance material is embedded. The [mesh generator](game/model.gd) creates a beveled silhouette, raised texture instances, controls and decorative parts. Some internals are simplified stand-ins sharing a hidden display origin. Part groupings, positions and proportions are artistic. The viewer has no firing logic or mechanical simulation.

Godot 4.8 reported 761,788 triangles summed across all model meshes with repeated instances counted. This includes hidden display meshes and excludes UI and lettering. The original GLB count is unknown. Use this as a close-up inspection experiment. The model still needs material and silhouette refinement and a lower-detail gameplay version.

[Blood source](blood/main.blood) specifies the reversible spread curve. The [viewer](game/studio.gd) interpolates an offline [lookup table](game/motion.txt). The reference values were generated independently with integer arithmetic and verified against Blood 0.0.30 using all 101 samples and a monotonicity/symmetry test. Run `bash experiments/inspection/verify.sh` with Python 3 and Blood 0.0.30 installed, optionally setting BLOOD_BIN. Native Blood linking remains unverified. Godot handles geometry, materials, interaction and drawing.

Run `bash play.sh --test` to include [viewer checks](game/check.gd). Verified 42 selection transitions, the isolated visibility of each piece, motion data and return to assembled state. Screenshots were captured from Godot on X11 software OpenGL. An injected F8 press in a disposable copy produced a root log with 42 entries and the requested selection. Local GPU performance and owner visual acceptance remain open.

[Start here](../../START_HERE.md) · [Turnover](../../turnover/current.md)
