# Dead Signal E01 — Linux playtest
Extract this project folder and open a terminal in the extracted directory containing play.sh and project.godot.

```bash
bash play.sh
```

The launcher finds Godot 4.8 as a portable binary, including the existing Downloads/games/Godot_Engine folder, or on PATH. If only the matching trusted ZIP is available there, it extracts the single binary to your private cache; no automatic network download or system installation. For a custom path:

```bash
GODOT_BIN=/full/path/to/godot bash play.sh
```

Diagnostics: `bash play.sh --diagnose`; headless gameplay tests: `bash play.sh --test`; optional import: `bash play.sh --import`. On hybrid NVIDIA Linux, explicitly requesting `DEAD_SIGNAL_GPU=nvidia bash play.sh` enables PRIME offload environment variables; default leaves graphics settings alone. Actual graphical play remains untested in the chat environment. You can still import project.godot in the editor and press F5.

Controls: WASD move; mouse aim; LMB fire; R reload; Shift sprint; Space jump; Q dash; V switch perspective; Esc pause. Recover all three signal cells and extract before the 150-second timer or health runs out.

This is an original source-project playtest, not a standalone Windows export or jam submission. No old game code/assets copied, no third-party assets, no music.
