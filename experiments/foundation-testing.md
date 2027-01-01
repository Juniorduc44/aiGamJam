# Running one foundation iteration

[Iteration table](foundation-plan.md) · [Experiment contract](CONTEXT.md) · [Evidence template](../_templates/experiment.md) · [Diagnostic principles](../research/sources/R003.md)

## Before changing a feature

Choose the earliest unresolved row whose prerequisites have evidence. Read its linked X cases and only the relevant subsystem. Write one prediction, one change, a repeatable setup, a successful case, a contrasting case and an acceptance limit. Mark provisional choices such as keys, speeds, clearance margins and timing so testing can change them. Keep the current playable route available.

From the repository root record `git status --short --branch`, `git rev-parse HEAD` and the engine version shown by the launcher. Use `bash play.sh --range-test` for E02 and `bash play.sh --test` for E01. Inspect assertions and errors as well as exit status. Reproduce on the unchanged build first. If a feature is absent, record the missing behavior and a working adjacent control. Add a focused regression case alongside the implementation.

## Diagnostic loop

```mermaid
flowchart TD
 A[Pick one row and predict the result] --> B[Reproduce baseline and control]
 B --> C[Implement one testable change]
 C --> D[Run focused checks and repeat on desktop]
 D --> E{Evidence complete?}
 E -- No --> F[Record gap and collect missing evidence]
 F --> G{Can continue this case?}
 G -- Yes --> D
 G -- No --> H[Mark blocked and select an independent row]
 E -- Yes --> I{Expected outcomes match?}
 I -- No --> J[Locate first divergence in trace]
 J --> K{New correction available?}
 K -- Yes --> C
 K -- No --> H
 I -- Yes --> L[Replay related controls and regressions]
 L --> M{Any regression?}
 M -- Yes --> J
 M -- No --> N[Link evidence and update status and turnover]
```

When a regression makes the range unusable, isolate or disable the candidate change and repeat the baseline on the last working configuration. Preserve unrelated edits. Follow [autonomous continuation](../_shared/autonomous-continuation.md) when a decision or dependency blocks a row.

| First divergence | Compare | Correct or isolate first |
|---|---|---|
| No request | Mapped press and release, focus, pause, active drill | Binding or input routing |
| Request refused | Current pose, clearance, cooldown, ammo and reason | Eligibility or feedback |
| Accepted but motion wrong | Intended pose, body dimensions, sweep, actual displacement | Collision, contact or transition order |
| Aim or region wrong | Camera ray, actor ray, obstruction, pose and region at query time | Transform order or collision mask |
| Wrong enemy response | Sight and sound separately, last cue, goal, path and displacement | Earliest mismatched perception or movement stage |
| Damage or credit wrong | Attack, life ID, region, applied HP delta and duplicate delivery | Contact resolution or retirement |
| Simulation correct but screen wrong | Recorded outcome and matching HUD, sound or animation frame | Presentation or interruption priority |
| Failure only after retry | Old and new identities, pending timers, input and reset policy | Lifetime and cleanup |
| Report disagrees | Timeline, interaction history, summary and drill versus session scope | Exporter or evaluator before changing mechanics |

## First iteration card · F01

**Hypothesis.** A player can deliberately pass under low cover and predict whether standing will succeed. Compare the same route before and after adding crouch. Start in an empty lane with no infected. Proposed input is C to toggle, subject to binding review. Use the current camera switch V and drill reset T.

| Step | Action | Expected result and evidence |
|---|---|---|
| 1 | Mark feet, eye and collider heights on a flat floor. Walk standing into the low entrance. | The player stops outside. Record pose, dimensions, contact and position. |
| 2 | Back up, crouch once and hold the key. | One transition. Feet remain grounded. Body, visible pose, camera and shot origin lower together. |
| 3 | Cross the threshold. Release and press again under the roof. | Standing is denied for clearance. No upward movement, eye pop, ammo change or deferred stand. |
| 4 | Switch view under the roof and back out while crouched. | Both views preserve stance and heading. No camera penetration or forced change of pose. |
| 5 | Stand in the open, then repeat with a high opening. | Standing succeeds once. The high opening admits the standing control. |
| 6 | Reset while crouched, then pause and resume during a second attempt. | Fresh drill begins standing at its safe spawn. No stale input, duplicate transition or stuck collision. |
| 7 | Repeat from the opposite camera and with a rapid second press. | Each accepted request resolves once. The player can explain a blocked rise and deliberately repeat the route. |

Run a deterministic clearance probe with clear, blocked and near-boundary heights using the declared margin. Retain its failure as a regression fixture. Repeat the F00 firing control while standing. If rising fails only beneath cover, inspect the proposed enlarged shape before changing animation. If the body clears but the camera enters the roof, inspect camera placement separately.

## Evidence and completion

Launch `bash play.sh` for manual review. The [graphics lab](../setup/graphics.md) can replay F00 inputs and render both modes on the private NVIDIA display. Use F8 after each named trial and F9 to locate the archive. Follow [log evaluation](../analysis/CONTEXT.md), including its repeated-export rule. The current exporter lacks stance decisions and some AI internals. Add only needed fields with the relevant iteration, test compatibility with an earlier export and mark unavailable fields unmeasured. Keep reports and raw identifiers private.

For each trial capture mapped intent → decision and reason → committed change → physical result → visible feedback → reset. Correlate by simulation tick, drill, actor life, item and request or attack where relevant. Use deterministic checks for state and arithmetic, debug overlays for geometry, desktop observation for readability and feel. A clean ZIP alone cannot establish a feature pass.

Copy the [experiment template](../_templates/experiment.md) when starting a row. Include this trial table in the dated record. Preserve previous results when retesting.

| Build and setup | Step, view and control | Expected and tolerance | Actual and evidence | Result and first divergence | Next check |
|---|---|---|---|---|---|
| Record commit, changes, engine, OS, scene, initial state and timing | Record exact actions | Define before testing | Link sanitized evidence, duration and player observation | Mark each case separately | Name a reproducible next action |

- **NOT_TESTED** means evidence is missing. **BLOCKED** names a concrete dependency and its recovery path. **FAIL** records a reproduced mismatch. **REVIEW** identifies ambiguous intent or feedback. **PASS** requires the row's positive, contrasting, interruption or reset cases as applicable, relevant regressions and required desktop observations. Keep partial results visible.
- Retest a changed shared component against its dependent rows. For example, a new pose reopens affected camera, region, visibility and strike cases. Run both suites after changes to shared player or input code. Keep unrelated verified results.
- Update the [iteration table](foundation-plan.md), link the record, and follow [project state](../project/CONTEXT.md) and [turnover](../turnover/CONTEXT.md) at meaningful milestones. Record any deferred work and the first next action. A completed experiment still needs a separate decision before integration into a larger game.
