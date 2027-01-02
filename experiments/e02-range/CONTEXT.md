# E02 · Firing range

**Question** — Can a player explain where their shot landed, which opponent heard it and when it is safe to move again? The goal is to test shared mechanics before choosing a larger level. [Player guide](../e01-survival-loop/game/README.md) · [Project overview](../../README.md) · [Reference study](../zombie-survival-study.md) · [Candidate checks](../extraction-mechanics-qa.md)

[Foundation plan](../foundation-plan.md) · [Review F8 exports](../../analysis/CONTEXT.md) · [First session findings](../../analysis/range-review.md)

## Range drills

[Zombie navigation trials](../awareness-navigation.md) connect perception to physical movement. Solo, Pair, Listeners and Circuit use a direct body check and a flat grid detour. Try the closed-gate comparison in Solo and save F8.

Keys below are defaults. [Esc → Keyboard controls](../e01-survival-loop/game/README.md#keyboard-controls) changes the layout in both modes. Use the in-game prompts for your assigned keys.

[Compact prop plan](../compact-prop-plan.md) · [Foundation field sheet](foundation.md) · 6 movement course · 7 cover and pickups · 8 solo · 9 pair · 0 circuit · Esc guide · H diagnostic regions · C crouch · Z prone outside the guided clearance lesson.

**5 · Crawl.** [Prone movement and clearance](crawl.md). Tap Z to lie down or stand, C to crouch.

**4 · Clearance.** [Playable crouch checklist and results](clearance.md). C toggles crouch.

Run `bash play.sh` (or `bash play.sh --range`) from the repo or ZIP. These are independent of the [first extraction run](../e01-survival-loop/playtest.md). A new drill restores health and replaces targets. Rounds spent stay spent. T repeats the current drill. E restores reserve outside Bench and Circuit.

1. **Anatomy.** Press 1. Fire at the chest, then at one shin. Check the victim ID, anatomical side, effective damage and remaining HP. Press F to compare magazines. A trainer can take damage without awarding a kill. At zero HP press T for a fresh target.
2. **Crossing.** Press 2. Follow a hand or foot while the trainer walks. Try V to compare cameras. Track hits separately from shots, presses and kills.
3. **Listeners.** Press 3 and stand still. Watch two quiet actors. Shoot the back wall once. Both should hear it. Use cover to draw one away or wait for WINDUP and dash sideways. Repeat without firing. Compare each actor's cue and state. A quiet finish is a valid play style.

![Chest hit on the stationary trainer. The display distinguishes the 25 damage dealt from 75 remaining HP.](anatomy.png)

![Two infected closing after a shot. Both now have line of sight.](listeners.png)

## From the owner's mechanics sheet to the experiment

The supplied *Zombie Survival | Mechanics, character builds and Competitive Diversity*, revision 0.1, is an approval draft. The rows below are implementation choices for this experiment. No blanket approval or leaderboard commitments are inferred.

| Scope | Running in this scene | Still to validate or build |
| --- | --- | --- |
| A · Character | Shared 19-region body, five pivots, side-specific legs. Head ×4, neck ×2, torso ×1, pelvis ×0.9, limbs ×0.65. Each leg independently reaches 25 applied damage before pursuit slows from 2.7 to 1.755 m/s. | A player movement capsule handles scenery. Target regions handle weapon and strike traces. Test stance changes, collision between actors, pose extremes and character art. |
| B · Movement | Existing extraction controls, two views, first-person zoom and dash. Foot noise uses grounded displacement. | Orbit, backward tuning and direction-by-gait accounting. |
| C · Items | One model digest and two instance digests. Fresh press, 12-round magazine, 0.23 s cooldown, 1.35 s reload. Swap cancels reload. Camera and avatar traces check cover. | Verify the real Glock grip and moving parts. Draw, spread, equipment pickup and drop, ownership, durable inventory and more weapons remain open. |
| D–E · Awareness | [Detection rules and tests](foundation.md#zombie-detection) cover posture, exposed regions, sunlight, noise, memory and the 0.85 m attack gate. | Projected shadows use physics samples. Navigation still uses the hall fixtures. |
| F · Evidence | Session-local player and opponent IDs, drill IDs, per-copy ammo, press history, attack and contact links, actual HP loss and lethal flag. Trainer kills excluded. | Incoming strikes have a separate in-memory list. Add unique strike IDs, durable deduplication, life records, movement bins and reconciled summaries before ranking. |
| G–I · Competitive Diversity | Practice counters only. A zero-shot session has no accuracy rate. | Keep clean escapes separate from avoiding detection. Combine hits and shots before computing ratios. Defer rankings, progression, payouts and publication until separately approved. |

## Verification · 2027-01-02

Run `bash play.sh --range-test`. [Checks](../e01-survival-loop/game/range/check.gd) passed 64 assertions with the default proxy. These include 38 region-centre rays from opposite directions, one actual reticle chest hit, a lethal head hit, dry fire, separate magazines, reload interruption, cover, memory, route around a divider, disengagement and a dodge. Centre rays isolate the boxes. Manual aiming at every moving part remains a human test. A generated single-mesh GLB fixture passed the extra import assertion. These historical checks preceded the private preview.

[Scene](../e01-survival-loop/game/range/bay.tscn) · [Drill controller](../e01-survival-loop/game/range/bay.gd) · [Shared body and sensing](../e01-survival-loop/game/range/body.gd) · [Pistol and traces](../e01-survival-loop/game/range/sidearm.gd) · [Local model preview](../e01-survival-loop/game/preview-glock.sh) · [Capture script](../e01-survival-loop/game/range/capture.gd)

For fresh frames on a display, from the game folder run `RANGE_FRAMES="$(mktemp -d)" godot4 --path . --fixed-fps 20 --disable-vsync --script res://range/capture.gd`. The two frames above used Xorg and software OpenGL. Human feedback on the cues, input and fun remains open.

## E02.03 · Private testing

[Firing hall](../e01-survival-loop/game/range/facility.gd) · [Trainer pistol](../e01-survival-loop/game/range/training_pistol.gd) · [Sounds](../e01-survival-loop/game/scripts/shot_audio.gd) · [Asset lookup](../e01-survival-loop/game/find-glock.sh) · [Report](../e01-survival-loop/game/scripts/report.gd) · [F8 verification](../e01-survival-loop/game/tests/report_check.gd)

F8 exports a private session ZIP. F9 opens logs beside the launcher. Share the latest ZIP deliberately for analysis. No automatic uploads. Four archives were validated in two modes. Controls and sampled motion are diagnostic data, not a full replay. The normal Linux launcher checks local assets, then authenticated GitHub CLI or noninteractive SSH for pinned original files. Use GLOCK_OFFLINE=1 to skip network retrieval. Private cache only. The fallback trainer and generated sound work without those assets.
