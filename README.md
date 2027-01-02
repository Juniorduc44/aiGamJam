# Experimental — Blood zombie lab

An isolated Godot 4.8 observation range for developing our own zombie. This branch starts from the reusable ICM skeleton and contains no main-game extraction or firing-range content. Do not merge it into main.

[Start here](START_HERE.md) · [Experiment plan](experiments/blood-zombie/CONTEXT.md) · [Turnover](turnover/current.md)

## BZ01 — Stationary anatomical study

![Front view of the original stationary infected in the observation room](experiments/blood-zombie/screenshots/front.png)

The current prototype is an original segmented rig with 19 individually addressable anatomical regions. The planted feet remain in place while its chest, head, shoulders and elbows cycle through a four-second idle pose. It has collision regions, not a damage model yet.

![Side view of the zombie demonstrating arm posture](experiments/blood-zombie/screenshots/side.png)

![Anatomy overlay in the observation range](experiments/blood-zombie/screenshots/anatomy.png)

Screenshots captured from the running Godot project via a software-rendered X11 display. They represent the actual prototype rather than concept art.

## Run

From this branch's repository root:

```bash
bash play.sh
```

Godot 4.8 is required. The launcher discovers the existing portable installation in `~/Downloads/games/Godot_Engine` or Godot on PATH. An explicit `GODOT_BIN` also works. Blood is optional for preview playback.

| Control | Function |
|---|---|
| A / D | Orbit the character |
| Mouse wheel | Zoom |
| Space | Pause idle |
| H | Toggle anatomical labels |
| R | Reset camera and animation |
| Esc | Quit |

## Blood experiment

Blood 0.0.30 is pinned. Its pose generator type-checks and passes four VM tests, including exact comparison of every reference CSV row. Native executable generation requires Clang 16+ and remains blocked in the test environment. The playback uses the independently generated, VM-verified reference fixture and labels it accordingly. No runtime Blood integration or state proof is claimed.

```bash
bash play.sh --test
bash rebuild-blood.sh --vm
# After installing Blood 0.0.30 and Clang/lld:
bash rebuild-blood.sh
```

The native rebuild first checks the fixture, tests and compiles the Blood program, then compares its output byte-for-byte against the reference. Only a successful comparison changes the preview's source label to native verified.

## Next iteration

Human observation and feedback, native Blood toolchain verification, a continuous skinned mesh and more organic idle behavior. The later plan includes Blood state invariants and comparison with GDScript. No integration into main is authorized.
