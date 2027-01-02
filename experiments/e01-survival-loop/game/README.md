# Dead Signal E02.03 — Linux playtest
Extract this project folder and open a terminal in the extracted directory containing play.sh and project.godot.

```bash
bash play.sh               # Current firing range
bash play.sh --extraction  # E01 extraction
```

The launcher finds Godot 4.8 as a portable binary, including the existing Downloads/games/Godot_Engine folder, or on PATH. If only the matching trusted ZIP is available there, it extracts the single binary to your private cache; no automatic network download or system installation. For a custom path:

```bash
GODOT_BIN=/full/path/to/godot bash play.sh
```

Diagnostics: `bash play.sh --diagnose`; headless extraction tests: `bash play.sh --test`; optional import: `bash play.sh --import`. On hybrid NVIDIA Linux, explicitly requesting `DEAD_SIGNAL_GPU=nvidia bash play.sh` enables PRIME offload environment variables; default leaves graphics settings alone. Scripted graphical runs passed. Human feedback is still open. You can still import project.godot in the editor and press F5.

## Menus

Use the mouse or Tab, arrows and Enter. Press Esc to pause. In the range, select a drill to start it immediately. Choose the active drill or Resume to keep your attempt. During extraction, check the map for your heading, remaining cells and exit. The camera button on the start and results screens shows the current perspective. Select it to switch.

## Keyboard controls

Press **Esc** and select **Keyboard controls**. You can also open it before starting extraction. Click the key next to an action, then press a new key. For example, click **C** beside Crouch and press **Ctrl**. Press an occupied key a second time to swap, or Esc to cancel. **Back** returns to the menu. Esc resumes a paused game.

Both modes share one local layout in Godot’s `user://keyboard.cfg`. Each change saves immediately. **Restore defaults** resets all 18 assignments. Esc, drill numbers 0–9, F8, F9 and mouse buttons stay fixed. The guide and prompts show your layout. F8 keeps the original action identifiers so the same checks work with custom keys. Written checklists use defaults. Run `bash play.sh --range-test` for isolated keyboard checks and range tests.

Default extraction controls — WASD move; mouse aim; LMB fire; R reload; Shift sprint; Space jump; Q dash; V switch perspective; Esc pause. Recover all three signal cells and extract before the 150-second timer or health runs out.

This is an original source-project playtest, not a standalone Windows export or jam submission. No old game code/assets copied, no third-party assets, no music.

## E02 · Firing range

Run `bash play.sh --range` for the range or `bash play.sh --range-test` for its checks. Use 1 for a trainer, 2 for a crossing target, 3 for two infected. Try a miss in drill 3 and watch both listeners. Move behind the dividers to break sight. Dash during WINDUP. You can practice without killing anything.

Hold RMB to align the sights or narrow the shoulder view. F swaps two separately tracked pistols. Each holds 12 rounds. R reloads from shared reserve. E refills the reserve outside Bench and Circuit, T replaces targets and resets health. Ammunition and session counters survive T. Progress resets when you quit. The range uses the same movement controls as extraction. Both modes share zombie senses. The range has a 19-region animated player rig and stance controls. Extraction uses its seven existing model boxes and standing movement.

**Stealth** — Try 8 and close the gate with B before you’re spotted. Press N to draw attention with sound, or fire to trigger full alert. Reopen with B and watch for sight. On a fresh attempt try Z immediately. Even a hand or foot can be seen. A visible shadow can draw an investigation. After confirmed sight, nearby cover hides your movement but the zombie can keep watching your last position. Get farther away behind cover and stay quiet to escape. Save with F8.

Press Esc to open the field guide. 4 and 5 teach clearance and crawl. Use C to crouch and Z to lie down or rise. Press H to see regions, 6 for traversal, 7 for cover and item tests (E take, G drop), 8 or 9 for one or two infected (B gate, N call), 0 for the combined route. F8 saves a private report beside the launcher and F9 opens that folder.

The fallback pistol is a placeholder. For a private model preview with the original experimental history on disk, run `bash preview-glock.sh /path/to/zombieSurvival`. The helper reads the pinned Git object to a temporary directory, checks it, runs the range tests, opens the scene and cleans up on exit. If you already have the trusted file, run `GLOCK_GLB=/absolute/path/to/glock.glb bash play.sh --range`. Check for LOCAL GLB and a mesh count. Confirm orientation, scale and slide in first person. The real art is excluded from this package.
