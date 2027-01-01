# Godot feasibility — 2027-01-02 (Asia/Manila)
Status: Godot preferred by owner, provisional for game jam; target export still blocked by absent templates. Keep Unreal/MetaHuman as independent future experiments; not installed.
Current GPU path — [private graphics lab](graphics.md) for NVIDIA rendering, input replay and frame timing. The historical device inventory below is superseded for this session.

Environment: earlier chat Linux workspace; Godot 4.8.stable.official.6b1d9928d, Python and Bash accessible; no Docker executable, no GPU device exposed, approximately 18 GiB workspace free and 9.3 GiB RAM available at initial inspection. This environment is not the owner's Linux workstation. Blender executable detected; not used.
Headless 3D smoke passed after deferred scene-tree initialization. [Original gameplay experiment](../experiments/e01-survival-loop/CONTEXT.md) runs under Godot in Compatibility rendering mode. Local human graphical test pending.
Windows target: configured x86_64 embedded PCK preset; attempted `godot --headless --path experiments/e01-survival-loop/game --export-release "Windows Desktop" /tmp/dead-signal.exe`. Failed because matching 4.8.stable Windows debug and release export templates were absent. No executable produced. Install matching templates on an authorized machine, retry, then test clean Windows machine or verify a browser alternative. Do not infer target readiness from headless simulation. Target selection remains provisional.

Owner reports `godot` is not on their local PATH. Prior user-supplied launcher uses `$HOME/Downloads/games/Godot_Engine/Godot_v4.8-stable_linux.x86_64` or its ZIP. New [portable launcher](../experiments/e01-survival-loop/game/play.sh) discovers that folder, nearby binaries, cache, or PATH; optional `GODOT_BIN` override. Existing matching ZIP can be extracted to user cache. No engine download or system configuration change. The reported path has not been checked on the actual owner workstation.

Graphical E01 capture succeeded using Xorg and Mesa llvmpipe. See [capture instructions](../experiments/e01-survival-loop/playtest.md). The headless renderer alone cannot capture these frames.
