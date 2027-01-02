# Trial 01 · Rebuild the Frame game art

**Goal.** Reproduce the selected isolated Frame render and establish that the rest of the viewer stayed intact. Work in an experimental checkout. The built [display mesh](art/frame.glb) is already included. For visual review alone run `bash preview-glock.sh` and choose **Frame** in the menu. Separate pieces obscure the finish when assembled.

[Contact sheet](views/astra01/comparison.jpg) · [Results, intermediate renders and limitations](trial-01.md) · [Assignment](astra-frame.md) · [QA standard](../../quality/visual-realism.md)

## 1. Identify the inputs

| Input | Pinned value |
|---|---|
| GitHub control | [46df51da](https://github.com/Juniorduc44/aiGamJam/commit/46df51da05a0e27f8be2021dcb7a206faf5e9ae012f330e577adce86d15130fb) |
| GitHub candidate | [53ff121e](https://github.com/Juniorduc44/aiGamJam/commit/53ff121e9522140e897b6bbdded1bfc4ca32b94d0af693c00768068d01383a45) |
| Local mirror equivalents | 05000d837a2efb2186b86f9017fe82787b6c14cd → 0598db1de9366e3a6915400e00c95317ab9e5ff9 |
| Build | Linux x86-64, Python 3.12.16, NumPy 2.3.5, Pillow 13.0.0, SciPy 1.17.0, VTK 9.3.1 |
| Runtime | Godot Standard 4.8 stable 6b1d9928d, OpenGL Compatibility, X11, Mesa 25.0.7 llvmpipe, 4× MSAA |
| Utilities | Bash, Git 2.56.1, GNU coreutils, cmp, ImageMagick 7.1.1-43 with convert and identify |
| Input rights | Original procedural display art. Owner-supplied tabletop photo reviewed only for the broad appearance of dark, worn polymer. Photo excluded from all outputs. No downloaded mesh, scanned texture, or required reference file. |
| Determinism | Fixed art parameters, no random seed. The generator sets one VTK SMP thread. Object-space shader noise uses a deterministic hash. |

The publication connector and local Git mirror use different object IDs. The [replay script](art/replay.sh) locates the commits that introduced this trial's assignment and GLB using local history. Check the reported revisions before interpreting a replay. Use a full clone with both commits.

## 2. Reproduce with a single command

Run from the experimental repository root. For a new environment, make a disposable Python 3.12 virtual environment outside the repository if the build packages are missing. The game preview itself only needs Godot.

```bash
git branch --show-current
git status --short
python3 _tools/workspace_check.py
# Optional isolated build dependencies
python3 -m venv "$HOME/.venvs/frame-trial01"
source "$HOME/.venvs/frame-trial01/bin/activate"
python3 -m pip install numpy==2.3.5 Pillow==13.0.0 scipy==1.17.0 vtk==9.3.1
```

Use a working graphical desktop or an authenticated virtual display. With no display set, the existing capture runner can invoke xvfb-run if available. For a custom engine path, export GODOT_BIN before starting. The validated run used preinstalled packages and an authenticated X11 display. The pip installation and automatic Xvfb fallback were not exercised.

```bash
# Example for software OpenGL on Linux
LIBGL_ALWAYS_SOFTWARE=1 LP_NUM_THREADS=4 bash experiments/inspection/art/replay.sh
```

The command creates a separate temporary clone, checks out the original control there, applies a three-file source patch and rebuilds the mesh. No prebuilt frame mesh is checked out at the control step. It checks the regenerated asset against the published bytes and all eight renders against the recorded images. It also runs the headless geometry audit, compares the other pieces, runs the regression suite and creates a fresh comparison sheet. Find the path in the first line of output. Inspect the temporary directory before removing it. The runner leaves the caller's worktree untouched.

Expected final message is `PASS: rebuilt GLB, 41 other pieces, regression suite and all 8 PNGs` followed by the path to the new sheet. On a different GPU, read the image mismatch procedure below.

## 3. How the selected result was made

1. **Record the defect.** The existing rectangular rim reads as a separate slab on the side and under oblique lighting. The intended result is a continuous turn across the finish boundary. Preserve the camera, illumination, HUD-free capture and existing named piece.
2. **Build one visual surface.** [frame.py](art/frame.py) interpolates two original art contours into supersampled masks. It smooths the signed distance fields, varies the crown and edge rounding and blends the strokes together. Flying Edges extracts the surface. Quadric simplification reduces it to the trial budget. Resampling the original field gradient restores smooth normals. The generator rejects inconsistent facing, unpaired edges, invalid normals and excessive triangle counts. It writes the positions, normals and indices into one GLB.
3. **Load only the named display piece.** [model.gd](game/model.gd) replaces the previous frame-only mesh builders with a GLTFDocument loader for that GLB. The loader requires a single mesh, assigns the frame material, and registers the result through the existing viewer helper. The rest of the build declarations and shared helpers are unchanged. Keep the sibling art directory beside the Godot project in this source checkout.
4. **Blend the finish.** [polymer.gdshader](game/polymer.gdshader) uses object-space coordinates to carry grain over the rounded surface. A soft mask varies roughness and relief across the tactile region. Smaller graphic impressions and the three-stripe mark are shader effects. The first pass eliminated the rectangular border but produced a wavy crest and coarse angular glints. See the [first side](views/astra01/first-side.png) and [first angle](views/astra01/first-angle.png).
5. **Correct the visible defects.** The selected pass regularized the top contour and used analytic gradients for grain, with less specular intensity and finer contrast. It retains restrained surface variation and the uninterrupted transition. Both art steps use the locked studio. Blood's earlier motion fixture remains unchanged.
6. **Review in motion.** Follow section 5. Keep the candidate separate from owner acceptance. The completed deliverable is the selected art and its build procedure. Rejected first-pass source is outside the replay range.

## 4. Manual replay and isolation checks

These commands document the same source path for troubleshooting. Begin in the full experimental checkout with the correct Python environment active and Godot available. The branch reset happens only inside the newly created scratch clone.

```bash
set -euo pipefail
unset STUDIO_CAPTURE BZ_FRAMES WORKER_CAPTURE WORKER_LOG_TEST WORKER_MOTION FRAME_CONTROL FRAME_OUT
root="$PWD"
d=experiments/inspection
base=$(git log -1 --diff-filter=A --format=%H -- "$d/astra-frame.md")
candidate=$(git log -1 --diff-filter=A --format=%H -- "$d/art/frame.glb")
git merge-base --is-ancestor "$base" "$candidate"
scratch=$(mktemp -d)
git diff --binary "$base" "$candidate" -- "$d/art/frame.py" \
  "$d/game/model.gd" "$d/game/polymer.gdshader" > "$scratch/source.patch"
git clone --quiet --no-checkout --no-local --branch experimental \
  --single-branch "$root" "$scratch/replay"
cd "$scratch/replay"
git checkout -q -B experimental "$base"
test -z "$(git status --porcelain)"
test ! -e "$d/art/frame.glb"
engine="${GODOT_BIN:-$(command -v godot4 || command -v godot)}"
"$engine" --headless --path "$d/game" --script "$root/$d/art/audit.gd" -- --baseline
bash "$d/frame-trial.sh" control
git apply --check "$scratch/source.patch"
git apply "$scratch/source.patch"
python3 "$d/art/frame.py"
git show "$candidate:$d/art/frame.glb" | cmp - "$d/art/frame.glb"
"$engine" --headless --path "$d/game" --script "$root/$d/art/audit.gd" -- --candidate
FRAME_CONTROL=control bash "$d/frame-trial.sh" pass02
timeout 180 bash play.sh --test
git diff --check
bash "$root/$d/art/compare.sh" .verification/frame/{control,pass02} "$scratch/comparison.jpg"
for view in side reverse angle near; do
    cmp "$d/views/trial-base/$view.png" ".verification/frame/control/$view.png"
    git show "$candidate:$d/views/astra01/$view.png" | cmp - ".verification/frame/pass02/$view.png"
done
```

| Stage | Check |
|---|---|
| Original | Frame 29 mesh nodes, 78,000 triangles. Whole studio 761,788 triangles including repeated instances. |
| Rebuild | 9,500 vertices, 19,000 triangles, one frame mesh. GLB SHA-256 `162891b25111461f88d593aaf6b34b2285d9fcb5053c0eb06876c5a8e776b02b`. Whole studio 702,788 triangles. |
| Scope | [Audit](art/audit.gd) prints the same OTHERS digest for 41 objects. It covers names, transforms, mesh arrays, labels and accessible instance data. It excludes material appearance and unavailable GPU buffers. |
| Renders | Four 1280×720 views per run. Find run.log, manifest.txt, shots.sha256, complete, pairs, overlays and differences in each run directory under .verification/frame. Successful cmp is silent. |
| Regression | Studio checks true, worker checks true, anatomy, appearance and cross-process persistence PASS. No script or shader errors. |

The [locked runner](frame-trial.sh) verifies [checksums](trial.sha256). The [camera script](game/frame_trial.gd) sets yaw / pitch / zoom for side (0.28 / 0.13 / 1.81), reverse (2.86 / 0.13 / 1.81), angle (0.82 / 0.31 / 1.48) and near (0.28 / 0.07 / 1.95). The viewer auto-fits each mesh. Judge the perceived form and finish at equal framing. The [comparison script](art/compare.sh) crops both images in each row identically, control left and candidate right.

## 5. Live acceptance procedure

From the current experimental root or a rebuilt scratch candidate run `bash preview-glock.sh`. Select **Frame** with the menu or press Right five times from the initial assembly. Press F8. Drag to orbit, scroll up, and press F8 again. In the new local logs/studio_*.json files confirm 42 entries, only Frame visible, and changed yaw, pitch and zoom. Escape returns to the grid. Let it settle. F8 should report phase 1 and 42 visible. Space returns to the assembly at phase 0 with 20 visible. Repeat the Space cycle. Wait for settled states on slow displays. Keep snapshots local.

Check the actual finish at normal size, especially the oblique edge. Review the [pair](views/astra01/comparison.jpg), [50% blend](views/astra01/side-overlay.png) and [difference](views/astra01/side-diff.png). Look for a disconnected plate, seams or clipping. In the assembly, unrelated grip panels remain over the body. Record the owner's choice, including tie or neither, together with any defects.

## 6. Troubleshooting and rollback

- **No display.** Verify a graphical session with a working OpenGL context. Restart on a free display if a previous X server left a stale lock. A headless test can validate geometry but cannot produce the visuals.
- **Headless tests stall after the studio count.** A previous graphical capture environment can request a frame from a headless process. The runner clears the capture variables and bounds the regression suite to 180 seconds. Inspect regression.txt on timeout.
- **Missing asset or wrong engine.** Confirm Godot 4.8 Standard, sibling art directory, complete history and the generator's exit status. Run the build inside the temporary clone. Never replace a control checksum to hide a mismatch.
- **Different GLB bytes.** Compare Python and library versions, architecture and the three-file patch. Inspect the topology check before continuing. Record a failed byte check even if the rendering looks similar.
- **Different PNG bytes.** Compare renderer, GPU, OpenGL, MSAA and engine versions. Repeat the unedited control on the same machine with a new run ID. Inspect pairs and differences. Keep cross-device variance separate from the same-device result.
- **Rollback.** For review of the original, open a disposable control clone as in section 4, stopping before git apply. No shared branch reset is necessary. For an authorized source rollback, reverse only the candidate's four art paths in a clean review branch, retest and record a new checkpoint. Preserve the trial history.
