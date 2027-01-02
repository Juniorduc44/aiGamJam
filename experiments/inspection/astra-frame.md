# Astra trial 01 · Frame only

**Trial executed.** See the [reproduction SOP](frame-sop.md) and [visual evidence](trial-01.md). The following is the preserved assignment.

**Original start instruction**
Read [START_HERE](../../START_HERE.md). Execute this trial on experimental. Produce a visible R2 improvement to the exterior of the existing nonfunctional Frame game prop, compare it to control, test it, and deliver a replayable final SOP. Stop after the frame. The owner decides visual acceptance.

## Scope and trial design
- The start point is the experimental commit containing this file and the four control renders. Record its actual SHA before editing. Prior published art revision is 23d85c04b5ab82386dfa0cd32c0906d7e5675719bf3bff1ae9988a5be41ed1a8. The owner will select the model and reasoning level. Record only settings and usage actually shown.
- Use [VR 0.3](../../quality/visual-realism.md), [comparison procedure](../../quality/visual-comparison.md) and the [prior frame review](realism-assessment.md). Initial defect hypothesis is the flat, visibly separate panel and weak curvature cues where the finishes meet. Inspect the images first. Aim for an integrated molded appearance at ordinary distance, visible in both side and angled views. Preserve intentional texture variation. Keep this a visual art experiment.
- Limit art changes to frame-specific functions in [model.gd](game/model.gd), [polymer shader](game/polymer.gdshader) or new frame-only art sources. Preserve the other 41 pieces, shared helpers, viewer, lighting, controls, capture harness, animation, character lab, main and skeleton. Regression tests may run across existing projects. No separate engine, language migration or general workspace redesign. Record which tools actually produced each output.
- Suggested cost control for this first trial is one focused pass plus one corrective pass if needed. Keep actual start/end time, active work vs render wait, retries, and token or credit deltas if available. Use “unavailable” for missing telemetry. Capture one control per machine and reuse it. Avoid repeated exploration of unrelated files.

## A. Establish a control before editing
From the root on Linux, use Git, Bash, Godot Standard 4.8, ImageMagick convert/identify, Python 3 and coreutils. Use a desktop display or an authenticated graphical X11 session. The script can use xvfb-run when installed without a display. Headless checks alone cannot produce these renders. Set GODOT_BIN to an absolute executable if needed.

```bash
git branch --show-current
git status --short
git rev-parse HEAD
python3 _tools/workspace_check.py
bash experiments/inspection/frame-trial.sh control
```

Confirm experimental and preserve unrelated work. Use unique run names if a path exists. The [runner](frame-trial.sh) checks [frozen files](trial.sha256), calls the [capture script](game/frame_trial.gd), hides the HUD, selects only Frame and records four 1280×720 orthographic views. It writes under `.verification/frame/<run>/`. Inspect run.log, manifest.txt, PNGs and complete. Files ending in pair.jpg show earlier on left, later on right. Overlay is 50/50. Diff is absolute RGB difference. A zero diff means no visible change. A higher value alone never earns a pass. The studio auto-fits the asset, so these views compare perceived appearance at normalized size.

[Side](views/trial-base/side.png) · [Reverse](views/trial-base/reverse.png) · [Oblique](views/trial-base/angle.png) · [Near](views/trial-base/near.png)

The original Godot 4.8 software OpenGL control and repeat produced identical PNGs in all four views. Other devices may vary. Use the local control for the candidate on that device. If a camera, light or baseline checksum fails, inspect the diff and recover the proper trial checkout. Preserve prior outputs. Do not regenerate the expected hashes to force a pass.

## B. Make, test and inspect a candidate
1. Save a trial log with defect, intended effect, reference source and limitations. Use the supplied photo for general artistic cues if accessible. If unavailable, mark that reference check pending. Record a specific visible prediction before the first edit.
2. Make one coherent change. Record source paths, exact edits or patch, settings, commands, tool versions, seeds, dependencies and outputs as you go. Supply a headless rebuild script for any generated art. Check intermediate outputs immediately.
3. Run these commands with the current run IDs. Repeat for a correction using a fresh ID and the same control.

```bash
FRAME_CONTROL=control bash experiments/inspection/frame-trial.sh pass01
bash play.sh --test
git diff --check
git diff --stat
git status --short
bash preview-glock.sh
```

4. Review the pairs at normal size first. Check reverse and near for clipping, new seams, shimmering and lost detail. In the viewer select Frame, orbit, zoom, press F8 and verify the new local JSON selection and visibility. Check return, dispersion and reassembly. Never publish local logs. Audit all changed files and shared code for edits outside the frame. Mark unrun checks NOT_TESTED. Preserve failure evidence. Revert only your own failed art changes if neither pass improves the control.

```mermaid
flowchart TD
 A[Confirm branch and capture control] --> B{Control valid?}
 B -- No --> C[Repair setup and retest]
 C --> A
 B -- Yes --> D[Change frame and record steps]
 D --> E{Regression checks pass?}
 E -- No --> F{Useful retry available?}
 E -- Yes --> G{Visible gain in two views?}
 G -- No --> F
 F -- Yes --> D
 F -- No --> H[Preserve baseline and failure report]
 G -- Yes --> I[Replay in clean checkout]
 I --> J{Replay confirmed?}
 J -- No --> K[Correct SOP or record blocker]
 J -- Yes --> L[Publish evidence for owner review]
```

## C. Deliver the final SOP and verify it
Create `experiments/inspection/frame-sop.md` from the actual successful run. Include prerequisites, starting revision, inputs and rights, ordered source changes and exact commands, expected outputs after each step, troubleshooting, test results, rollback and limitations. Provide a reproducible source patch or commit range from the recorded starting point. Link original and final captures, overlay, difference and rejected attempts. Keep the control untouched. If blocked, publish a clearly labeled partial report and outstanding steps.

For a clean replay, create a disposable local clone from the exact start revision, on a local branch named experimental. Run control there. Apply only the documented changes from the candidate commit or binary-safe patch, regenerate all derived files from source, run the candidate capture and tests again. Compare the regenerated PNGs against the first candidate with cmp or ImageMagick. Explain any variance and record whether the same visible result was reproduced. A checkout of finished binaries alone does not establish reproducibility.

Update the [README](../../README.md), [AI log](../../ai-disclosures.md), project state and turnover. Follow the [checkpoint procedure](../../_tools/CONTEXT.md) for partial and final milestones. Publish only experimental and verify its remote head. End with owner review pending until explicitly accepted.

## D. Decide whether Extra High helped
Record a row for each independent run. Use the same initial SHA, task, harness, tools, time allowance and review criteria for a lower-effort comparison. Keep runs separate. Present unlabeled A/B images at equal size before revealing settings. Ask which looks more convincingly molded and whether either is worth keeping. Allow a tie or neither.

| Mode and SHA | Time / usage | Attempts | Side and angle gain | Regression / replay | Owner preference |
|---|---|---|---|---|---|
| Requested Extra High · 53ff121e | 6m42 build and viewer checks / effort and credits unavailable | 2 | Border removed in both views | Passed / byte match | Pending |
| Matched lower-effort run | pending | pending | pending | pending | pending |

A single run can demonstrate improvement and reproducibility. Claims about the extra cost require comparable usage data and a second run. Stop here and report the evidence. No automatic expansion to the other pieces.
