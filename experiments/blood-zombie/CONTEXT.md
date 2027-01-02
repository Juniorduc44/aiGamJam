# BZ01 — Stationary zombie observation
Status — active experiment, independent of the main game. Human evaluation pending.

## Goal
Build an original human-shaped infected rig with 19 individually addressable anatomical regions. Keep the character's feet planted while breathing, swaying, turning its head and shifting its arms. Observe its visual silhouette and movement from any side. Blood is the experiment's pose generator and state verifier. Godot is the existing rendering technology. No Godot native extension is required for this first experiment.

## Architecture
```mermaid
flowchart LR
 A[Blood pose generator] --> B[Versioned pose table]
 B --> C{Schema and bounds valid?}
 C -- Yes --> D[Godot rig playback]
 C -- No --> E[Reject table and report]
 D --> F[Observation range and screenshots]
 F --> G[Human inspection]
 G --> H[Next isolated iteration]
```

## Plan
| Phase | Output | Required evidence |
|---|---|---|
| BZ01a | Isolated pinned toolchain and plan | Compiler version or precise blocker; no edits to main |
| BZ01b | Original stationary anatomical rig, lit range, orbit camera | Real Godot frames; 19 region identifiers and both sides verified |
| BZ01c | Blood emits versioned idle pose table | Compile and test; compare deterministic fixture; Godot validates incoming data |
| BZ02 | Continuous skinned original mesh and idle/walk/swing transitions | Bone and region transform alignment; repeatable contacts; leg impairment visibly changes gait |
| BZ03 | Blood verification experiment for state transitions | Explicit finite model, invariants and counterexamples; no claim of general proof |
| BZ04 | Evaluate performance and integration | Measure against simple GDScript; owner review only; no merge into main |

Boundary — this work does not replace the game engine or main gameplay. Blood pre-alpha API changes require a pinned release. Real asset reuse needs provenance and license review. The experimental artwork is original.

## Acceptance
- 19 named regions: head, neck, chest, abdomen, pelvis, paired shoulders, upper arms, forearms, hands, thighs, shins and feet.
- Root stays fixed. Pose repeats continuously. No simulation of chasing, attacks, player stats or weapons is required for BZ01.
- Camera can rotate around and zoom toward the subject.
- Preview clearly states whether source is Blood output or a fallback. Failed Blood compiler/validation never silently claims success.
- README shows actual rendered frames and the next proposed test. Main remains unchanged.

## Entry
[Branch routing](../../START_HERE.md) · [Project state](../../project/current-state.md) · [Turnover](../../turnover/current.md).
