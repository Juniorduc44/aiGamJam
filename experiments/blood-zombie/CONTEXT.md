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

## BZ01 checkpoint 002 — 2027-01-02

- BZ01a: Blood 0.0.30 installed in a disposable home; version, type check and lint verified.
- BZ01b: Godot 4.8 procedural rig and range rendered; 19 collision region IDs, head motion, fixed feet and root, cycle and rejected invalid data tested. Controls implemented; human gameplay observation still pending.
- BZ01c: four VM tests pass including all 120 reference rows. Native tests/build refused because Clang 16+ is absent. CSV is a Python-generated reference verified by Blood VM, not native executable output. Remaining native step: install Clang/lld in an isolated toolchain and run the rebuild script. Do not change the source label until byte equality is proven.
- Visual evidence: [front](screenshots/front.png), [side](screenshots/side.png), [anatomy](screenshots/anatomy.png). 1280×720 Godot X11 OpenGL software-rendered frames, not an assessment of physical hardware performance or realism.
- Next: owner visual inspection, native Blood validation, then BZ02 skinned character/motion. Fun/visual acceptance is **not tested by owner**.

[Launch](../../play.sh) · [Rebuild](../../rebuild-blood.sh) · [Godot checks](game/tests/check.gd) · [Blood source](blood/main.blood)

## BZ01d checkpoint 003 — 2027-01-02 — character creation and identity

Owner reported liking BZ01 and requested character customization and saved unique builds. Added an independent appearance editor on top of the existing 19-region rig before moving to BZ02.

- Scope: live skin tone and continuous custom color, relative pallor plus three undertones, four hair styles, custom hair/eye and clothing colors, height, body and facial widths/eye spacing, camera views, preserved observation mode.
- Identity: [versioned record/persistence contract](character-records.md). Stable per-character SHA-256, canonical appearance hash, immutable revision hash, and 19 derived anatomical IDs. New and Duplicate mint independent identities; load restores precisely the saved appearance and ID.
- Automated acceptance: dimensions and collision region size follow approved inputs; every appearance field changes its hash; key order unchanged; exact save and read-back, old revisions retained, corrupt input refused; region IDs stable across edits and distinct on duplication; separate Godot process restores saved build. Test runner uses disposable profile.
- Visual acceptance: [deep ash](screenshots/character_ash.png), [pallid](screenshots/character_pallid.png), [shape and gear](screenshots/character_shape.png), [saved library](screenshots/character_library.png) from actual X11 frames. New editor human evaluation pending.
- Blood status unchanged: VM-verified reference idle, native compiler unavailable. Existing original procedural rig remains stylized; true continuous skinned mesh and native Blood validation remain next phases. No merging into main.

[BZ02 worker](worker.md) is a separate GLB trial. Start with `bash play.sh --worker`.

## Native evidence · 2 January 2027

[Linux run](https://github.com/Juniorduc44/aiGamJam/actions/runs/53316162988) on [ee5c57e](https://github.com/Juniorduc44/aiGamJam/commit/ee5c57e49defccf52237cde306b67baf52304daa30ba639145c1287d207b38ff) supersedes the earlier Clang blocker for BZ01c. The [pinned workflow](../../.github/workflows/pose.yml) verified the Linux compiler archive before executing [the rebuild](../../rebuild-blood.sh). Four tests passed on each of the VM and native paths, lint reported zero findings, and the native output matched all 120 rows of [idle.csv](game/idle.csv) byte for byte. SHA-256 `faefe323a97fcec33db833ac5f12ad8c84f35330dfd13452e0c5a929c15f485e`. The committed data remains the original reference fixture. Its display label now records both checks. No compiler is required to play it.
