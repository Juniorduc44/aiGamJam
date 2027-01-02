# Experimental turnover 008

BZ02 · 2027-01-02 · experimental only. [Infected worker](../experiments/blood-zombie/worker.md) runs with `bash play.sh --worker`. Blender GLB, 19 regions, walk in place, chest hit and recovery, F8 snapshot and X11 captures checked. [VR 0.3 build sheet](../quality/asset-build.md) sets trial budgets. Studio lighting updated. Next review shoulder seams and foot contact, then test gameplay camera and crowd performance when authorized. R2 acceptance remains open. Main unchanged.

Date — 2027-01-02. Branch experimental. Prior published checkpoint 5c5367e76e006c40427ab6ed9d8cc380adfcce76ea6e0c1f721d207c75400e8d. Skeleton baseline 3622d5e23c65f0eb2c65b60b7c7a53e24c8dd03753371b0b2c7aac4195d1f0ec.

Read [START_HERE](../START_HERE.md). [Plan](../experiments/blood-zombie/CONTEXT.md) · [Identity contract](../experiments/blood-zombie/character-records.md) · [state](../project/current-state.md) · [README](../README.md).

Completed — BZ01d added three-tab character editor to prior rig, with palette and arbitrary RGB, independent pallor and undertone, four hair styles, configurable eye/hair/gear colors, height/body/head/jaw/nose/eye spacing, orbit and close-up and observation modes. SHA-256 identity, build and immutable revision plus derived 19 anatomical IDs. Local verified JSON save, restore, duplicate and new, integrity validation and full-hash copy. Prior BZ01 user liked; new editor pending owner acceptance.

Evidence — `bash play.sh --test` passed original anatomy/pose and new character tests, independent Godot processes persisted/restored record and appearance, independent Python SHA-256 cross-check passed. Actual 1280×720 software X11 captures of deep ash, pallid, shape and library. Native Blood still blocked on Clang; VM-verified idle fixture retained and labeled. No realistic skin or exact skin collision mesh; no authenticity/anti-cheat claim. No main-game damage/telemetry integrated.

Next — owner pulls experimental and runs `bash play.sh`; evaluates skin, proportions, save/reload. Native Clang/Blood check and BZ02 continuous mesh remain future actions. Only experimental authorized for publication.

## F8 experimental snapshots
Press F8 at any time in the running character lab to immediately write a new timestamped JSON snapshot into the experimental worktree root `logs/` directory. Includes current appearance (even unsaved), character record when valid, identity, pose, camera, FPS and all 19 region transforms and local box sizes. Each press creates a separate file; holding the key does not repeat. No continuous recording or upload. Generated JSON is ignored by Git. The directory is relative to the Godot source project, not the shell working directory. This is a source-only checkpoint; runtime acceptance is pending. In observation mode the terminal prints the full path.
