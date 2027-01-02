# Experimental turnover 006

G01.2 · 2027-01-02 · experimental only. [Visual realism standard](../quality/visual-realism.md) and [frame assessment](../experiments/inspection/realism-assessment.md) added. Frame shader only: filtered grain, tactile zone and restrained highlights; geometry and other 41 part definitions unchanged. Preliminary R2, R3 target blocked on close-up defects and missing alternate lighting evidence. Godot tests and 31 X11 animation samples passed; identical endpoints. Owner acceptance and GPU performance remain pending; run `bash preview-glock.sh` and choose Frame.

Date — 2027-01-02. Branch experimental. Prior published checkpoint c634cf6594d6918f6dadbcce5cdac9714c320dbe18a5cfeb25e95ffca7fe4965. Skeleton baseline 3622d5e23c65f0eb2c65b60b7c7a53e24c8dd03753371b0b2c7aac4195d1f0ec.

Read [START_HERE](../START_HERE.md). [Plan](../experiments/blood-zombie/CONTEXT.md) · [Identity contract](../experiments/blood-zombie/character-records.md) · [state](../project/current-state.md) · [README](../README.md).

Completed — BZ01d added three-tab character editor to prior rig, with palette and arbitrary RGB, independent pallor and undertone, four hair styles, configurable eye/hair/gear colors, height/body/head/jaw/nose/eye spacing, orbit and close-up and observation modes. SHA-256 identity, build and immutable revision plus derived 19 anatomical IDs. Local verified JSON save, restore, duplicate and new, integrity validation and full-hash copy. Prior BZ01 user liked; new editor pending owner acceptance.

Evidence — `bash play.sh --test` passed original anatomy/pose and new character tests, independent Godot processes persisted/restored record and appearance, independent Python SHA-256 cross-check passed. Actual 1280×720 software X11 captures of deep ash, pallid, shape and library. Native Blood still blocked on Clang; VM-verified idle fixture retained and labeled. No realistic skin or exact skin collision mesh; no authenticity/anti-cheat claim. No main-game damage/telemetry integrated.

Next — owner pulls experimental and runs `bash play.sh`; evaluates skin, proportions, save/reload. Native Clang/Blood check and BZ02 continuous mesh remain future actions. Only experimental authorized for publication.

## F8 experimental snapshots
Press F8 at any time in the running character lab to immediately write a new timestamped JSON snapshot into the experimental worktree root `logs/` directory. Includes current appearance (even unsaved), character record when valid, identity, pose, camera, FPS and all 19 region transforms and local box sizes. Each press creates a separate file; holding the key does not repeat. No continuous recording or upload. Generated JSON is ignored by Git. The directory is relative to the Godot source project, not the shell working directory. This is a source-only checkpoint; runtime acceptance is pending. In observation mode the terminal prints the full path.
