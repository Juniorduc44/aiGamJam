# Browser games · from a playable scene to a measured build

Use this route when the target is an interactive game in a browser. Start with the [project profile](../project/profile.md) and [environment assessment](../setup/CONTEXT.md). Keep this shared template engine-neutral. Put the selected runtime, quality budgets and game rules in the project branch. A developer can run this procedure without access to the reference books.

**Already have a bug?** Start with the [local symptom and repair guide](browser-fixes.md). It includes a decision tree, repair steps and control cases. The reference list is optional. The checker runs on Python 3.10+ using only the standard library.

For shared rankings, the optional [arcade name workflow](arcade-names.md) covers guest play, first claim, returning owners, competing claims and recovery limits.

## Choose the next test

```mermaid
flowchart TD
 A[Browser target] --> B[Record device and scene budget]
 B --> C{Clean export opens?}
 C -->|No| X[Fix paths, dependencies or capability detection]
 X --> C
 C -->|Yes| D[Freeze baseline and record camera]
 D --> E{Simulation and input pass?}
 E -->|No| I[Inspect clock, collisions and input state]
 I --> E
 E -->|Yes| F{Matched views and motion pass?}
 F -->|No| J[Isolate materials, animation or audio]
 J --> F
 F -->|Yes| G[Record a representative run]
 G --> H{Evidence check}
 H -->|Invalid| K[Repair record and file references]
 K --> H
 H -->|Untested| L[Acquire missing device or evidence]
 L --> G
 H -->|Fail| M[Isolate the fault and change one variable]
 M --> C
 H -->|Pass| N[Human review and release decision]
 N -->|Revise| M
 N -->|Accepted| O[Record build and rollback revision]
```

Follow the [continuation procedure](../_shared/autonomous-continuation.md) if a retest remains blocked. Preserve failures and advance independent work. On a context switch leave the next test in [turnover](../turnover/CONTEXT.md).

## 1. Define a repeatable scene

- Use the [experiment contract](../experiments/CONTEXT.md) to identify the player's action and observable success. Record build, exact dependencies, scene seed, route, field of view, input script and one visible landmark. Capture an unedited baseline before improving the presentation.
- Agree on internal drawing-buffer dimensions, renderer, workload count and unit, minimum average FPS, p95 and p99 intervals, minimum duration and frames. Set limits before testing. Use separate records for startup, steady traversal and the busiest interaction. Distinguish browser window size from actual render size.
- Serve a clean production export at the intended root or subpath. Check first load, reload and cache refresh. Inspect network and console output for missing files, shader errors and rejected promises. Check what happens with acceleration unavailable. Identify the observed adapter and mark software rendering as fallback even if the graphics API exists.

## 2. Test the loop before scaling up

| Evidence key | Reproducible probe | Failure route |
|---|---|---|
| input | Start by gesture. Move, aim, act, change tools and release keys. Repeat after losing focus, pointer lock or resizing. Confirm no latched action or extra shot. | Clear transient inputs on transitions. Distinguish camera motion from UI events. |
| freeze | Pause mid-action. Compare before, held and resumed transforms, cooldowns, animation, audio and simulation time. Repeat through a declared unpausable state. | Separate wall and simulation time. Discard elapsed paused time before the first step back. |
| ai | Begin across a thin obstacle within attack range, then move around its end. Mirror the fixture. Test a narrow passage and a group tracking a moving target. Verify that every route stays inside collision bounds and no hit crosses cover. | Inspect clearance, edge connectivity, line of sight and stopping order. Compare nearby contacts to an exhaustive search before reducing search cost. |
| animation | Inspect planted feet, joint alignment, contact at the damage frame, death and restart. Test a second actor sharing geometry. Re-evaluate the same simulation sample. | Isolate rig pivots, clip phase and coordinate scale. Keep mutable transforms per actor. |
| audio | Start after a user gesture. Check left, right, near and far cues, focus loss and resume. Check for multiplying loops after restart. | Check listener orientation, attenuation and audio clock ownership. |

Apply only relevant mechanics. Add project checks for any other release-critical behavior, including progress or save/load where applicable. A missing test is not evidence of inapplicability.

## 3. Inspect the frame and diagnose cost

```mermaid
flowchart LR
 A[Reproduce a missed budget] --> B{Which change reduces cost?}
 B -->|Fewer pixels| C[Inspect fill, shadows and post passes]
 B -->|Fewer objects| D[Inspect submissions, culling and pose updates]
 B -->|Fewer agents| E[Profile navigation and neighbor queries]
 B -->|First use only| F[Inspect decoding, upload and compilation]
 C --> G[Restore target settings and retest]
 D --> G
 E --> G
 F --> G
```

Record render evidence using the [asset workflow](asset-refinement.md). Match camera, subject scale and exposure. Keep a close-up, a moving view and a crowded frame. Move a light past a subject and compare with lights off. Check directional shading, surface relief and reflections separately. Inspect silhouettes and UI with expensive effects disabled. Re-enable passes individually. Verify that transparent surfaces, reflections and overlays composite in the intended order. An effect that hides a required cue fails visual review.

## 4. Capture frame intervals locally

The optional [ES module](../_tools/browser_frames.mjs) has no external dependencies. Include it in a diagnostic build using your bundler's local path. Start after warm-up. Call the render hook once after the final pass of an actual frame. Wire the interrupt hook into pause, context loss, phase transitions and buffer changes, including those between renders. Use the same phase name throughout a sample.

```js
import { beginFrames } from './browser_frames.mjs'
const sample = beginFrames('play')
function afterFrame(phase, canvas) {
  return sample.rendered(phase, canvas.width, canvas.height)
}
function onBreak(reason) {
  sample.interrupt(reason)
}
function complete(run) {
  return Object.assign(run, sample.finish())
}
```

Use the actual drawing-buffer size. The first frame anchors the clock, so 101 submissions yield 100 intervals. A false return or exception means to log the interruption and start a new sample. Loss of visibility or focus cancels the capture. The result measures host submission intervals, with no guarantee of GPU completion. Save the resulting record locally. Repeat the [sampler tests](../_tools/test_browser_frames.mjs) using `node --test _tools/test_browser_frames.mjs` with Node 20+ if you change the module.

## 5. Record and evaluate

From the repository root, copy the [run template](../_templates/browser-run.json) once per scenario. Use private evidence paths and remove credentials, personal data and licensed reference pages from shared reports.

```bash
mkdir -p .verification/scene-01
cp _templates/browser-run.json .verification/scene-01/run.json
python3 _tools/browser_game_check.py .verification/scene-01/run.json
```

The untouched template returns exit 3. Fill the agreed target and actual fields separately. Use `native` or `fallback` for both backend fields. Name the browser and version, renderer, machine class, build and scenario. Set count to zero for a workload with no actors. Warm up first, then record consecutive *rendered* frame intervals in milliseconds from a monotonic clock in `frames_ms`. Include hitches. Capture stopped, hidden, resized or scaled runs separately. Do not trim a failed sample to make it eligible.

For example, after inspecting a console log, a passing entry can read `{"status":"PASS","evidence":["console.txt"]}`. If a game has no AI, use `{"status":"N/A","reason":"No agents in this game"}` for that check.

Use a nonempty file below the run folder for every PASS or FAIL, with paths relative to the JSON. Keep render, input and console checks in scope. Give reasons for optional N/A and all NOT_TESTED entries. Record failures even if another check lacks evidence. Inspect the files yourself. The [checker](../_tools/browser_game_check.py) validates records, local file presence and timing, and cannot judge image quality or honesty of a measurement.

| Exit | Result | Next action |
|---|---|---|
| 0 | PASS | Inspect artifacts, repeat under sustained load, record the worst run and request [release review](../release/CONTEXT.md). |
| 1 | FAIL | Read failed keys, fix the first reproducible fault, then rerun the affected scenario. |
| 2 | INVALID | Fix schema, units, path or data errors. Preserve the original input for diagnosis. |
| 3 | NOT_TESTED | Supply missing evidence or repeat on the correct target. A fallback pass applies to that fallback only. |

The [source notes](../research/browser-methods.md) explain the choices. Use [the tool tests](../_tools/test_browser_game_check.py) after changing the format or thresholds.
