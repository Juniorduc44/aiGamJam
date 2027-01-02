# Experimental — Character lab and parts studio

[Asset refinement](quality/asset-refinement.md) · [Iteration record](_templates/asset-iteration.md)

**Browser games** · [Development and test flow](quality/browser-games.md) · [Find and fix a fault](quality/browser-fixes.md) · [Offline checker](_tools/browser_game_check.py)

## Glock frame · Owner review and comparison gallery

**Plan** · ChatGPT Pro Max · [Version and model credits](experiments/inspection/gallery.md#plan-and-ai-attribution)

[Compare the grip, top and underside at identical angles in Godot](experiments/inspection/finish.md)

The separate panel used to hide the 19 and most of the fitted grip texture. Both assembly modes now show the original texture. The panel stays available in the grid. The finish changes how light catches the top rim, underside and heel. The fitted mesh and both baked maps are unchanged.

| Before · Rectangular panel | After · Frame 19 exposed |
|:---:|:---:|
| ![Earlier assembly with a separate panel and raised dots](experiments/inspection/views/finish/before/assembly.png) | ![Revised Godot assembly with the fitted pattern and 19 visible](experiments/inspection/views/finish/after/assembly.png) |

### Earlier shape comparison

The owner judged the early frame below the realism of the supplied references. The fitted Frame 19 remains the comparison baseline. The new finish is still under visual review.

| Trial 01 · Earlier frame | Frame 19 · Fitted replacement |
|:---:|:---:|
| ![Earlier game mesh under neutral light](experiments/inspection/views/history/trial-above.jpg) | ![Replacement game mesh from the same angle and light](experiments/inspection/views/history/fitted-above.jpg) |

[See the owner screenshots, rejected passes, plan and AI credits](experiments/inspection/gallery.md) · [Browse the earlier 88 Godot screenshots](experiments/inspection/studio-gallery.md) · [Review the changes to all 42 pieces](experiments/inspection/parts02.md)

The two views use the same Blender lighting and gray material. The optional parts review passed the graphical retest. Run `bash preview-glock.sh --motion` to open it.

## Experimental workspace

An isolated Godot 4.8 observation range for developing our own characters and zombies. The branch starts from the reusable ICM skeleton and contains no main-game extraction or firing-range content. Do not merge it into main.

[Start here](START_HERE.md) · [Experiment plan](experiments/blood-zombie/CONTEXT.md) · [Identity contract](experiments/blood-zombie/character-records.md) · [Turnover](turnover/current.md)

## Frame 19 · Default preview

Run `bash preview-glock.sh --frame` to start with **Frame** alone, or `bash preview-glock.sh` to see the fit in the assembly. Drag to orbit and scroll to zoom. Press Space twice to return from isolation through the grid to the assembly. The separate grip panels are available in the grid and no longer cover the assembled frame. The existing slide still carries the study label for 17.

[Fit procedure and checks](experiments/inspection/frame19.md) · [Fitted GLB](experiments/inspection/art/frame19.glb) · [Original assembly in Blender](experiments/inspection/views/frame19/assembly.jpg)

![Fitted display mesh rendered in Blender with studio lighting](experiments/inspection/views/frame19/frame.jpg)

## Trial 01 · Archived comparison

The comparison below shows the earlier 19,000-triangle study. Its locked Godot images predate the active fitted asset.

![Original on left, revised frame on right. Same camera and light.](experiments/inspection/views/astra01/comparison.jpg)

[Rebuild SOP](experiments/inspection/frame-sop.md) · [Full views, overlays and test results](experiments/inspection/trial-01.md) · [Original assignment](experiments/inspection/astra-frame.md)

## BZ02 · Infected worker

Run `bash play.sh --worker`. Click to trigger a hit reaction, W switches between walking in place and idle, H shows the 19 regions, F8 saves a local snapshot. The default `bash play.sh` still opens the editor.

![Walk cycle and reaction](experiments/blood-zombie/screenshots/walk.gif)

Previous mesh on the left, Blender worker on the right, both using the same lab pose.

![Matched captures](experiments/blood-zombie/screenshots/comparison.jpg)

[Overlay](experiments/blood-zombie/screenshots/overlay.png) · [Worker evidence](experiments/blood-zombie/worker.md) · [VR 0.3 build sheet](quality/asset-build.md) · [AI disclosure](ai-disclosures.md)

## G01 — Glock parts studio

[Lighting trial](experiments/inspection/views/frame-light.png) uses a gray background, lower ambient light, rebalanced key and rim, and 4× MSAA. Geometry is unchanged. This is a presentation comparison only. Earlier captures below retain the previous lighting.

Run `bash preview-glock.sh` to inspect the assembled study. Click **Disperse all**, select any of the 42 cells, then drag and zoom to inspect it. **All pieces** and **Reassemble** restore the full model. Press **F8** for a local snapshot. The [studio notes](experiments/inspection/CONTEXT.md) cover the Blood animation tests, model scope and controls.

### G01.3 — Historical visual progress plan

Owner feedback: the last two iterations show insufficient visible progress. [Progressive comparison plan](experiments/inspection/realism-progress-plan.md) defines frozen captures, version overlays and reference appearance boards. Trial 01 above implements the frame comparison.

### G01.2 — Historical frame study

![G01.1 historical capture: studio dispersing all 42 pieces and returning to assembled view](experiments/inspection/views/disperse.gif)

Choose **Frame** from the menu, then scroll to zoom and drag to rotate. The [visual realism standard](quality/visual-realism.md) defines cumulative R0–R4 gates. This frame is historically assessed as **R2 candidate**, not accepted under the new standard. The revised finish has filtered polymer grain, a darker tactile zone and controlled highlights. Other 41 part definitions and frame geometry are unchanged. [Assessment and before/after evidence](experiments/inspection/realism-assessment.md). The GIF above is the prior G01.1 animation; screenshots below show G01.2.

![Isolated frame](experiments/inspection/views/frame.png)

![Oblique frame inspection](experiments/inspection/views/frame-oblique.png)

[Previous finish](experiments/inspection/views/frame-before.png) · [Opposite side](experiments/inspection/views/frame-opposite.png) · [Closer view](experiments/inspection/views/frame-close.png)

![Glock visual study](experiments/inspection/views/assembled.png)
![42 individual pieces](experiments/inspection/views/spread.png)

## BZ01d — Character creation lab

![Deep brown base skin tone with adjustable cool-ash pallor, short textured hair and live anatomical rig](experiments/blood-zombie/screenshots/character_ash.png)

Choose from 14 base skin-tone swatches spanning deep brown through pale, or use the full custom RGB color picker. Set living, pallid or infected complexion independently of base color. Adjustable pallor and neutral, cool ash or olive undertones preserve distinct skin tones.

![Light pallid complexion with bald hairstyle, custom eye and clothing color in close-up](experiments/blood-zombie/screenshots/character_pallid.png)

Inspect head and face proportions, body width and height, select four hair styles, choose hair and eye colors and customize shirt, pants and boots. The rig retains 19 anatomical regions and its four-second stationary idle.

![Shape and gear tab showing height, body width, facial proportions and clothing colors](experiments/blood-zombie/screenshots/character_shape.png)

### Save a unique character

Name a character and choose **Save build**. **Saved builds** lists verified local revisions; select one to restore its exact appearance and identity. **Duplicate** makes a new identity with the same appearance. **New** starts from the default appearance. Save and load are available even if native Blood is not installed.

![Verified saved-build library with identities, build hashes and copy controls](experiments/blood-zombie/screenshots/character_library.png)

- Character ID: SHA-256 of a random identity nonce; stable across changes.
- Build hash: SHA-256 of canonical normalized appearance data; identical builds match.
- Revision hash: SHA-256 of the complete record; different edits generate new revisions.
- Anatomical regions: stable derived identifiers for each character, ready for future telemetry.
- The library stores immutable JSON revisions in Godot's local application data directory. Use Folder to see them and copy the full hashes from the library. No network/account service or authentication is claimed.

The screenshots are actual 1280×720 Godot frames rendered on a software X11 display. Current geometry is a procedural segmented rig; realistic continuous skin/mesh, detailed surface textures and gameplay/damage integration are not implemented yet. The prior [BZ01 front](experiments/blood-zombie/screenshots/front.png), [side](experiments/blood-zombie/screenshots/side.png) and [anatomy](experiments/blood-zombie/screenshots/anatomy.png) frames are historical.

## Run

From this branch's repository root:

```bash
bash play.sh
```

Godot 4.8 is required. The launcher discovers the existing portable installation in `~/Downloads/games/Godot_Engine` or Godot on PATH. An explicit `GODOT_BIN` also works. Blood is optional for preview playback.

| Control | Function |
|---|---|
| Appearance / Shape & gear / Saved builds | Character editor tabs |
| Observation mode | Hide the editor, inspect existing rig |
| Front / Side / Back / Face close-up | Camera views |
| A / D | Orbit the character |
| Mouse wheel | Zoom |
| Space | Pause idle |
| H | Toggle anatomical labels |
| R | Reset camera and animation |
| Esc | Quit (prompts about unsaved changes) |

## Verification

```bash
bash play.sh --test
bash rebuild-blood.sh --vm
# After installing Blood 0.0.30 and Clang/lld:
bash rebuild-blood.sh
```

The launcher runs anatomy, pose, appearance, all hash fields, duplicate identity, per-region IDs, save/load, tamper rejection and separate-process persistence checks using an isolated temporary profile. Independent Python SHA-256 cross-check also passed on a generated fixture. The X11 capture run saved two characters and restored a verified record via the library.

Blood 0.0.30 is pinned. The existing idle pose generator type-checks and passed four VM tests, including comparison of every reference CSV row. Native generation requires Clang 16+ and remains unverified/blocked in this environment. Playback uses the VM-verified reference fixture and labels it accordingly. Editor and identity hashing use Godot; no runtime Blood integration or state proof is claimed.

## Next iteration

Owner visual evaluation of the editor and local save/load, native Blood toolchain verification, a continuous skinned mesh and more organic movement. Later phases explore Blood state invariants and comparison with GDScript. No integration into main is authorized.

## F8 experimental snapshots
Press F8 at any time in the running character lab to immediately write a new timestamped JSON snapshot into the experimental worktree root `logs/` directory. Includes current appearance (even unsaved), character record when valid, identity, pose, camera, FPS and all 19 region transforms and local box sizes. Each press creates a separate file; holding the key does not repeat. No continuous recording or upload. Generated JSON is ignored by Git. The directory is relative to the Godot source project, not the shell working directory. This is a source-only checkpoint; runtime acceptance is pending. In observation mode the terminal prints the full path.

[Capture script](experiments/inspection/game/record.gd) writes PNGs to STUDIO_CAPTURE on a graphical Godot run. The README GIF uses the rendered frames with extended holds at both endpoints. [Archived Trial 01 material](experiments/inspection/game/polymer.gdshader).
