# Frame 19 · Fitting a Blender study to the G01 viewer

2027-01-02 · Juniorduc44/aiGamJam · experimental · [Starting revision](https://github.com/Juniorduc44/aiGamJam/commit/4745ad50b8afee082df9c5c7cc6142b6c5371b712ccde8dd200352218a022395)

The owner requested a replacement for the **Frame** slot. The [fitted asset](art/frame19.glb) is a sealed, nonfunctional game prop in the viewer's arbitrary art units. Its proportions follow the existing composition. No physical measurements or mechanical interfaces are implied. The remaining 41 pieces retain their previous shapes, positions and names, including the slide's “17” study label.

![Frame 19, isolated Blender render of the fitted GLB](views/frame19/frame.jpg)

## Preview in Godot 4.8

Use the root of the experimental checkout. No separate model download, editor import, Python or Blender is required for the viewer. Set `GODOT_BIN` to an absolute executable path if the launcher cannot find Godot.

| Command | Expected result |
| --- | --- |
| `bash preview-glock.sh --frame` | Only Frame is visible. The menu selects it and the camera opens close. |
| `bash preview-glock.sh` | Both assemblies expose the original grip and 19. Select the separate panels in the grid. |
| `bash preview-glock.sh --check` | Runs the studio tests without a window. Look for `Frame 19 verified` and `Studio checks true`. |
| `bash play.sh --test` | Includes studio, character, worker and save/load tests. |

Drag to orbit and scroll to zoom. Press F8 to save a local JSON snapshot under `logs/`. From isolation, press Space to see all 42 pieces, then Space again to reassemble. Select Frame in the menu to revisit it. The focus shortcut uses the same selection function as the menu.

![Blender review of the assembled Godot scene](views/frame19/assembly.jpg)

These original Blender Cycles renders predate the [Godot grip and surface revision](finish.md). The assembly uses Godot scene transforms and includes the panel instance positions recorded at creation in a temporary copy. UI and 3D text are omitted. X11 could not open in the build environment. Check the actual window for shading, flicker and frame rate before judging visual acceptance. R2 remains open.

## How the fit changed

1. **Record the baseline.** The prior [Trial 01](trial-01.md) loader attached a procedural shader to a 19,000-triangle mesh. The audit recorded the 41 other pieces before the swap. Those assets, the camera rig and the motion data were held fixed.
2. **Adapt the silhouette.** Start with the original Blender study's game export. The [fit script](art/fit_study.py) maps its drawing coordinates through smooth curves across the upper silhouette, central contour and base. It adjusts depth under the existing panels. It rejects a reversed local transform at any sampled vertex, transforms the normals and tangents, and updates the mesh bounds. The input and output have identical triangle indices, UV data and embedded image bytes.
3. **Review the assembly.** The first profile showed a bright sliver along the upper edge. A second pass changed the vertical curve to close it. A final pass moved two shaded impressions under the viewer's detail pieces. Check both profiles and a three-quarter view for exposed background. At this stage, the old side panels still interrupted the stipple in the assembled view.
4. **Load the result.** [model.gd](game/model.gd) reads the one-mesh GLB with its embedded color and normal images. The original material stays on the mesh. The [finish shader](game/frame_finish.gdshader) on the display instance now reads both maps from that material. [open_frame.gd](game/open_frame.gd) selects the existing Frame by name, with the angle and zoom used by the historical side capture.
5. **Verify and preserve.** [check.gd](game/check.gd) checks the selection, one visible piece, fitted bounds, triangle count, texture dimensions, UVs, tangents, all 101 motion samples, the grid and reassembly. A deliberate substitution of the old mesh in a separate copy failed the material check. Archive the earlier [SOP](frame-sop.md) with its original evidence.

## Reproduce the isolated review

Use Blender 4.3.2 in a fresh background process. This reads the published GLB directly. The script uses the shortcut's viewing angle and its own framing and lights. Render differences across Blender versions and devices are possible.

```bash
d=experiments/inspection
blender -b --factory-startup -t 8 --python-exit-code 1 \
  -P "$d/art/render_fit.py" -- /tmp/frame19-review.png
```

For matched Godot captures on a graphical workstation, run `bash experiments/inspection/frame-trial.sh frame19_review` with a fresh run name. Its default comparison is the historical trial control. The [original replay](art/replay.sh) still targets Trial 01.

## Rebuild the fitted GLB from the owner's study

The editable Blender source and the pre-fit export remain in the owner's separate `Frame_19_Complete_01.zip` archive. The public viewer includes the finished fit. Rebuilding from source requires the exact `Frame_19/Game/Frame_19.glb` from that archive. Use Python 3.12, NumPy 2.3.5 and SciPy 1.17.0 as tested.

```bash
d=experiments/inspection
src=/path/to/Frame_19/Game/Frame_19.glb
python3 "$d/art/fit_study.py" "$src" --check
sha256sum "$d/art/frame19.glb"
```

The check regenerates in memory and compares every byte. Omit `--check` to write the fitted GLB in a disposable checkout. If the source hash fails, verify the original archive. Keep the sibling art directory beside the game directory when moving this source preview.

| Evidence | Result |
| --- | --- |
| Study export SHA-256 | `b7763c91102a8f0ca747d374fd26f149e1a8ae83c1f0488dec4cacd541bdec70` |
| Fitted GLB SHA-256 | `b523bfddf72cb35d2e3099a18f881b1c1508ac797b006e32967170c29a4ea604` |
| Frame / scene | 16,400 triangles / 700,188 including repeated instances and hidden pieces |
| Surface | Two embedded 2048 × 2048 maps, one material, one mesh |
| Other 41 pieces | Same headless [audit](art/audit.gd) hash before and after, `5f3a482313b9904e814bbae600215e6f3d9f3b3950a785385d90b7fa5ce18df0`. Headless drivers can omit GPU instance buffers. |
| Godot 4.8 stable | Both startup paths passed with headless flags. Synthetic F8 recorded Frame alone among 42 entries. Escape, Space, menu and arrow selection passed. Full regression suite passed. |

For rollback or comparison, open the starting revision in a separate checkout and run its default preview. Keep the matching loader and asset together. Replacing just the file with the old GLB will fail validation.
