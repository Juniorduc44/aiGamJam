# BZ02 · Infected worker trial
Run `bash play.sh --worker` from the experimental root. W toggles walking in place and idle. Click a body region for recoil. A/D orbit, wheel zooms, H shows region names, Space pauses, F8 writes a local JSON snapshot and Esc exits. The standard character editor remains separate.

![Walking and hit reaction](screenshots/walk.gif)

## Asset card
- **Role and evidence.** Test a recognizable industrial infected at normal lab distance. Orange vest, hairline, tapered clothing and boots replace the old primitive appearance. R1 candidate. R2 requires independent reference review and gameplay evidence. This is an original procedural art trial.
- **Build.** Run `blender -b -t 2 -P experiments/blood-zombie/art/worker.py` from the repository root to regenerate the [GLB](art/worker.glb) with [Blender 4.3.2 source](art/worker.py). Godot 4.8 loads it at runtime from the source checkout. Metres, +Z facing, 19 regional meshes attached to the existing rig. This fixed preset uses rigid joints. A continuous weighted skin and editor customization are pending.
- **Budget.** Godot counted 9,356 worker triangles, one shared override material, vertex colors and one 256² procedural noise normal map. Existing 19 box areas handle selection. No locomotion capsule or LOD variants. No paid or third-party character art.
- **Comparison.** [Baseline](screenshots/baseline.png) and [candidate](screenshots/worker.png) use the same rig pose, 1280×720 lab, 48° FOV, yaw 0.18, zoom 3.05, time 0.8, stride 0.21, 4× MSAA and software OpenGL. [Equal blend](screenshots/overlay.png) and [side by side](screenshots/comparison.jpg) use the same crop. [Oblique](screenshots/oblique.png) and [reaction](screenshots/hit.png) show the second view and torso response. Review shoulder seams, foot contact and the abrupt transition into the vest.
- **Test.** [Godot test](game/tests/worker.gd) checks 19 attachments, mesh budget, projected chest click, hip movement and recovery. F8 snapshot routine verified with 19 regions and last hit. [Worker script](game/worker.gd) uses the existing Blood-verified idle table. Walk and recoil use GDScript. The GIF samples a scripted reaction. No damage, navigation or main-game connection.
- **Pending.** Owner verdict, 10 m recognition, gameplay run, continuous skin, export packaging and 20-actor performance remain open. See [build sheet](../../quality/asset-build.md).

## Reproduce
With a graphical display, create an empty output directory and set WORKER_CAPTURE to its absolute path. Run `WORKER_MOTION=1 godot4 --path experiments/blood-zombie/game --fixed-fps 20 --script res://tests/worker.gd`. The test writes the originals plus 24 motion samples. From that directory with ImageMagick installed, run the following commands.

```bash
convert baseline.png worker.png -crop 430x660+425+45 +repage +append comparison.jpg
convert baseline.png worker.png -compose blend -define compose:args=50,50 -composite -crop 430x660+425+45 +repage overlay.png
convert -delay 8 -loop 0 walk*.png -crop 470x680+405+25 +repage -resize 260x -colors 96 -layers Optimize walk.gif
```
