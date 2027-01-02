# Parts review 02 · 2027-01-02

[Full Godot gallery](studio-gallery.md) · [Frame history and owner review](gallery.md)

**Experimental review only.** The fitted Frame 19 is the minimum visual standard. No other piece has earned that verdict yet. The [previous build](https://github.com/Juniorduc44/aiGamJam/commit/7970ff8f0ede15db3d2dea2a502f298d5d6c31ae432f7b2d94212c1569db80c4) remains the normal startup. The review inherits its frame loader, geometry and two 2048 maps. All shapes are original, nonfunctional display art in arbitrary units.

## Review in Godot

Run `bash preview-glock.sh --motion` with Godot 4.8. Use F for a short kick animation, M for a swap gesture and T to switch between normal and quarter speed. Press Space for the parts grid. Choose a part, drag to orbit and use the wheel to zoom. Escape returns to the grid. Run `bash preview-glock.sh` to compare with the earlier assembly or add `--frame` to see the reference finish.

[Motion](game/feedback.gd) uses timed visual poses, rejects overlap, cancels on inspection and returns to rest. There is no gameplay integration, hit detection, ammo simulation or real-world mechanism. The [review model](game/candidate.gd) stays isolated from [the original](game/model.gd). The default slide still reads 17. Review mode reads G19 / STUDY.

![Blender assembly review, with UI and lettering omitted](views/parts02/assembly.jpg)

## Review procedure

1. Before another edit, use the row below to select one visual defect. Record the intended correction, target distance, previous revision and suitable artistic reference. Hold the camera and render settings fixed. Aim for at least the fitted frame's finish at inspection distance. Use the [visual gates](../../quality/visual-realism.md) and [comparison requirements](../../quality/visual-comparison.md).
2. Keep edits in the candidate. Run `bash preview-glock.sh --check` for both models and `bash play.sh --test` for all regressions. Inspect the chosen cell, its neighbors in the assembly and the return from both motion clips. Verify at normal distance and in close-up. Record clipping, flat highlights and changes to silhouettes.
3. Reproduce the comparison from the repository root. Use Bash, Godot 4.8, Blender 4.3.2, ImageMagick and coreutils. Both versions are in this checkout. Use a new output directory for every run.

```bash
out=$(mktemp -d)/evidence
WIDTH=2380 SAMPLES=8 bash experiments/inspection/art/review_parts.sh "$PWD" "$PWD" "$out"
(cd "$out" && sha256sum -c manifest.txt)
```

4. [Godot export](art/board.gd) arranges the 42 mesh groups in viewer order. [Blender Cycles](art/render_board.py) uses the same orthographic camera, three area lights, gray background and AgX look for both versions. These are diagnostic boards. They omit lettering and the grip MultiMesh. The assembly review includes the dotted grip from a temporary capture of instance transforms. Keep original PNGs and a digest for repeatability. Review the overlay for displaced contours and the difference image for unintended changes. Pixel change alone earns no credit.
5. Require visible improvement at the stated distance and no regression from either angle. For an unclear result keep the prior version active. Record the failure and retry one change. Require reference review, live visuals and owner assessment before promotion. Keep experimental separate from main and skeleton.

| Angle | Prior | Review | Overlay | Difference |
| --- | --- | --- | --- | --- |
| side | [base](views/parts02/base_side.png) | [candidate](views/parts02/candidate_side.png) | [overlay](views/parts02/overlay_side.jpg) | [diff](views/parts02/diff_side.jpg) |
| oblique | [base](views/parts02/base_oblique.png) | [candidate](views/parts02/candidate_oblique.png) | [overlay](views/parts02/overlay_oblique.jpg) | [diff](views/parts02/diff_oblique.jpg) |

## Iterations and limits

- The original counted 700,188 triangles including hidden pieces and repeats. The [first reduced pass](views/parts02/v2.jpg) exposed black cylinder faces. Correcting triangle winding restored the highlights on cylinders and coils. The [lighter revision](views/parts02/finalparts.jpg) removed floating accents but had no proven close-up parity. Rejected for inspection.
- The [close-up comparison](views/parts02/close.jpg) shows the original, lighter trial and restored resolution from top to bottom. Columns show the slide, sleeve and coil. A later pass capped the dark coil ends and corrected a stripe that showed through the assembled grip. The final review counts 919,148 triangles. This exceeds the 10–30k first-person target. It is an inspection model. No measured frame time, GPU budget, gameplay LOD or performance claim.
- Godot headless checks covered both models, all selections, rest poses, finite transformations, interruption and overlap at simulated 30, 60 and 144 Hz. The full regression suite passed. X11 remained unavailable. Live rendering and input are unverified for this pass.
- **VC01 and VC03 incomplete.** The previous fitted frame guides artistic quality. Matched photographic references for every part are missing. The initial edits were batched before individual defect cards and both locked views were established. The ledger below is retrospective and supplies starting criteria for the next iteration. VC02 and VC04 have reproducible model comparisons. VC05 and VC06 remain open per part. VC07 awaits review. VC08 records rejected attempts. No R2 award. The hidden pieces remain visual proxies.

## Piece ledger

Read the contact sheets left to right, seven cells per row. Counts exclude the instanced grip dots. Each row records the pass and what still needs close-up review. Shared changes alone leave the piece below the required standard.

| Cell | Piece | Prior | Review | Change or limit | Next visual check |
| --- | --- | ---: | ---: | --- | --- |
| 1 | Slide | 138840 | 214028 | Front accents and corrected study label|Flat side finish and highlight continuity |
| 2 | Barrel | 4620 | 10360 | Rounded highlights and contrasting bands|Check hard color transitions |
| 3 | Guide rod | 2880 | 7660 | Rounded end highlights|Inspect bright edges at grazing angles |
| 4 | Recoil spring | 35840 | 35868 | Corrected dark faces and closed ends|Check end shading |
| 5 | Frame | 16400 | 16400 | Existing fitted reference|Reject any material or contour regression |
| 6 | Grip panels | 5400 | 5400 | Smaller staggered dots|Panel reads as a separate plate |
| 7 | Backstrap | 67500 | 67500 | Alternating rib lengths|Inspect edge repetition |
| 8 | Trigger | 5404 | 8468 | Side accent|Silhouette still angular |
| 9 | Trigger insert | 2700 | 13500 | Fine accent bars|Check overlap with adjacent piece |
| 10 | Magazine body | 9420 | 45824 | Raised accents, corrected stripe|Check assembled occlusion |
| 11 | Floorplate | 2700 | 40500 | Edge line and rib group|Inspect under low light |
| 12 | Front sight | 3660 | 5764 | Dark surround|Check contrast from rear |
| 13 | Rear sight | 13500 | 18900 | Dark accents|Check rear readability |
| 14 | Magazine catch | 18900 | 21600 | Reverse face accent|Inspect both sides |
| 15 | Slide stop | 16200 | 18900 | Contrasting inset|Check highlight scale |
| 16 | Slide lock | 2700 | 18900 | Raised bands|Inspect end-on contrast |
| 17 | Cover plate | 21600 | 24300 | Centered accent|Face still flat |
| 18 | Trigger pin | 1920 | 4596 | Reverse accent and bevel|Check rim at maximum zoom |
| 19 | Housing pin | 1920 | 4596 | Reverse accent and bevel|Check rim at maximum zoom |
| 20 | Block pin | 1920 | 4596 | Reverse accent and bevel|Check rim at maximum zoom |
| 21 | Firing pin | 6360 | 6932 | Rounded cap highlights|Inspect simple proxy silhouette |
| 22 | Spacer sleeve | 2880 | 4596 | Rounded cap highlights|Inspect simple proxy silhouette |
| 23 | Pin spring | 25088 | 25116 | Face shading and end caps|Inspect curves and highlights |
| 24 | Spring cup L | 5400 | 5400 | Face shading and end caps|Inspect curves and highlights |
| 25 | Spring cup R | 5400 | 5400 | Face shading and end caps|Inspect curves and highlights |
| 26 | Safety | 2880 | 4596 | Rounded cap highlights|Inspect simple proxy silhouette |
| 27 | Safety spring | 10752 | 10780 | Face shading and end caps|Inspect curves and highlights |
| 28 | Extractor | 6752 | 6752 | Shared finish only|Blocky proxy needs individual art pass |
| 29 | Plunger | 1920 | 3064 | Rounded cap highlights|Inspect simple proxy silhouette |
| 30 | Plunger spring | 17920 | 17948 | Face shading and end caps|Inspect curves and highlights |
| 31 | Bearing | 1920 | 3064 | Rounded cap highlights|Inspect simple proxy silhouette |
| 32 | Sight screw | 4620 | 5764 | Rounded cap highlights|Inspect simple proxy silhouette |
| 33 | Catch spring | 6336 | 5404 | Face shading and end caps|Inspect curves and highlights |
| 34 | Lock spring | 8128 | 7196 | Face shading and end caps|Inspect curves and highlights |
| 35 | Locking block | 8100 | 8100 | Shared finish only|Blocky proxy needs individual art pass |
| 36 | Trigger housing | 5400 | 5400 | Shared finish only|Blocky proxy needs individual art pass |
| 37 | Connector | 6752 | 6752 | Shared finish only|Blocky proxy needs individual art pass |
| 38 | Trigger spring | 13504 | 12572 | Face shading and end caps|Inspect curves and highlights |
| 39 | Trigger bar | 6752 | 6752 | Shared finish only|Blocky proxy needs individual art pass |
| 40 | Follower | 5400 | 5400 | Shared finish only|Blocky proxy needs individual art pass |
| 41 | Magazine spring | 14336 | 14364 | Face shading and end caps|Inspect curves and highlights |
| 42 | Base insert | 3660 | 4232 | Rounded cap highlights|Inspect simple proxy silhouette |

**Reproduction check.** A repeated Godot export and Blender render of all four boards matched the original pixels (ImageMagick AE = 0 per board). Metadata can differ. [Original image digests](views/parts02/originals.sha256). The first rerun caught a duplicate model reset that left the candidate board empty. Removing the redundant reset restored all 42 entries. The script checks for all entries before rendering.

## Validation 03 · 2027-01-02

**Hold promotion.** [Alternate Blender lighting](views/parts02/second_light.jpg) leaves the slide face dark and several proxies visibly blocky. Cycles used the candidate oblique board at 2380 pixels wide, 12 samples and area lamp positions (6, −4, 5), (−5, 1, 3), (−1, −4, −3). This is a material review, separate from the Godot graphics test.

The new [Godot event test](game/review_test.gd) failed once because the controls immediately overwrote the F8 notice. The two-second hold fixed that. The repeat passed at fixed 60 Hz with both speed states, kick, overlap rejection, grid interruption, all 42 isolations, reassembly, swap, visible pose restoration and F8 feedback. Full project regressions and 23 workspace unit tests passed.

For a desktop run, use `bash preview-glock.sh --graphics`. It automatically captures the review assembly, two motion states, the grid and 42 parts twice. The local archive includes screenshots and a log. Inspect it for private paths before sharing. Image counts cannot establish visual acceptance. [CI](../../.github/workflows/inspection.yml) requests the same test on a virtual X11 server and checks crop variation.

The virtual Linux worker exposed Godot 4.8 and Blender 4.3.2. Xorg failed to create listening sockets. No display, VNC, GPU device, Docker, Xvfb or Wayland session was found. The tool registry provided no connected graphical runner. Checked [Godot display behavior](https://docs.godotengine.org/en/4.6/classes/class_displayserver.html) and [Ubuntu virtual X server support](https://manpages.ubuntu.com/manpages/jammy/man1/xvfb-run.1.html). Headless Godot uses the dummy renderer. Verify a successful graphics job or desktop archive before recording a rendered pass.

### Graphical run 53276835682

[CI evidence](https://github.com/Juniorduc44/aiGamJam/actions/runs/53276835682) · Godot 4.8, virtual X11, Mesa llvmpipe, VSync unavailable. All 88 checksums matched the downloaded artifact. Two-angle review exposed framing failures despite the automated pass. The swap left the bottom of the viewport and tall alternate views crowded the UI. A new camera margin assertion reproduced the swap defect and failed the first adjustment. The second adjustment passed headless testing. The capture runner now draws on request. The simulation still advances at fixed 60 Hz. Check the next graphical run before closing framing. Hardware frame times and owner acceptance are separate.

### Graphical retest · 2027-01-02 · PASS for tested interactions and framing

[Run 53277800773](https://github.com/Juniorduc44/aiGamJam/actions/runs/53277800773) tested commit 1516324f0dc03af4c9d9c34a47fc65704cbec7ba29fb57b8331da5ffc46fffd2. Godot 4.8, 1280×720, X11, Mesa llvmpipe. The archive digest and [88 image checksums](views/parts02/runtime.sha256) were verified after download. The swap now fits the default viewport and the tall alternate views clear the UI. The headless suite and 23 workspace unit tests passed. This supersedes the earlier display limitation for virtual X11. No physical GPU performance or VSync verdict.

![Assembly, kick, swap and grid](views/parts02/runtime.jpg)

[All 42 selections, both light setups](views/parts02/runtime-parts.jpg). The independent visual milestone stays below the frame standard. The slide goes dark in alternate lighting, the grip panel seam remains apparent and several small pieces still use block silhouettes. Do not promote on the strength of test counts.
