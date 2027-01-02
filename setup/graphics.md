# Private Godot graphics lab

[Environment](environment.md) · [Foundation tests](../experiments/foundation-testing.md) · [Tool procedure](../_tools/CONTEXT.md)

Run from the checkout root. The project still uses Compatibility OpenGL. This separate launcher starts an authenticated virtual X11 display without TCP, renders on the local NVIDIA GPU via VirtualGL EGL, and stops the display on exit. Input goes to this isolated display only. No personal desktop, game distribution or system installation is involved.

## Select a test

| Command | Evidence |
|---|---|
| `bash _tools/gpu_lab.sh capture` | Anatomy and Listeners PNGs for manual inspection |
| `bash _tools/gpu_lab.sh input` | X11 mouse turn, three presses, V, W and F8 verified from events and history |
| `bash _tools/gpu_lab.sh clearance` | F01 guided 19-step camera and crouch replay with F8 evaluation |
| `bash _tools/gpu_lab.sh crawl` | F02 movement, both blocked rises and reset during crawl |
| `bash _tools/gpu_lab.sh fight` | E01 combat route, both cameras and one kill |
| `bash _tools/gpu_lab.sh evade` | E01 zero-shot route, three cells and exit |
| `bash _tools/gpu_lab.sh benchmark` | Crossing, fixed camera, 20 seconds warmup and three 60-second samples |
| `bash _tools/gpu_lab.sh vulkan` | Experimental presentation diagnostic, expected to fail on this Xvfb backend |

Inspect the printed evidence directory inside ignored `.verification/graphics/`. Keep raw footage, reports, identifiers, model and driver packages private. The range uses `GLOCK_GLB` or the local avigora.glb when available. Verify the HUD or start event for model identity. Audio is dummy. Inspect the actual output, including visual pose and clipping. An input replay cannot assess human comfort or sound. Captures use a fixed simulation rate. Never use their elapsed time as a performance measurement.

## Decision path

```mermaid
flowchart TD
 A[Need rendered evidence] --> B{Prepared runtime and matching driver?}
 B -- No --> C[Check prerequisites and authorized setup]
 C --> D[Verify renderer in capture log]
 B -- Yes --> D
 D --> E{NVIDIA and clean output?}
 E -- No --> F[Separate driver discovery from display and presentation faults]
 E -- Yes --> G[Run input probe and inspect images]
 G --> H[Record case evidence and human checks still open]
 F --> I[Continue headless logic tests while addressing the affected route]
```

## Rebuild on a compatible machine

The runtime is local to this checkout. Check Debian 13 amd64, Godot 4.8, NVIDIA device access and `nvidia-smi` driver 620.85.02, GLVND, Vulkan loader, Git, Python 3, Bash, curl, apt, dpkg, mcookie and xauth. Allow several GB of private disk. If absent and approved, run `bash _tools/prepare_gpu_lab.sh` once. Existing runtime directories are preserved. Recheck vendor packages, hashes and compatibility on a driver or OS change. Use `GODOT_BIN` for a different executable path.

The [preparation script](../_tools/prepare_gpu_lab.sh) extracts the [matching NVIDIA package](https://download.nvidia.com/XFree86/Linux-x86_64/620.85.02/) and [VirtualGL 3.1.5](https://github.com/VirtualGL/virtualgl/releases/tag/3.1.5) after checking pinned SHA-256 values. It uses Debian-signed package indexes for [Xvfb](https://packages.debian.org/trixie/xvfb), xdotool and dependencies. It relocates the xkbcomp directory in a private Xvfb copy and starts it from the package root. No system driver or package installation. Retain upstream license files. No redistribution clearance is implied. To stop using the lab, launch normally with `bash play.sh`. No global rendering variables are changed.

## Verification record

2027-01-01 UTC, base 69121bb, Debian 13, Godot 4.8 stable, RTX 4090 Laptop, 1280 × 720. The original Weston run used Mesa llvmpipe and failed pointer constraints. Device management and CUDA access alone did not enable graphics. Loading matching user-space libraries and using Xvfb with VirtualGL produced NVIDIA OpenGL frames. X11 mouse and keyboard events reached the range and produced a consistent F8 archive. [Diagnostic launcher](../_tools/gpu_lab.sh) and [timing probe](../_tools/range_benchmark.gd).

Vulkan discovery succeeded under X11. Godot selected NVIDIA Vulkan 1.4.357 but reported surface present-mode errors even on exit 0. The Wayland comparison fell back to software. Keep the Vulkan probe separate. Retest presentation on a native NVIDIA-backed display before making any Vulkan claim. No renderer migration is needed for this project.

### Crossing timing

The [timing script](../_tools/range_benchmark.gd) samples wall-clock intervals between frame post-draw callbacks, with VSync disabled. One static first-person camera facing a moving trainer, local Glock, dummy sound and no firing. The warmup lasted 20 seconds. The game continued between samples. These intervals include host and virtual display overhead. Setup downloads and automated tests overlapped part of the run. Use a quiet host for comparisons. This measures neither GPU-only render time nor latency to a physical screen.

| Sample | Frames in approximately 60 s | Median ms | 95th percentile ms |
|---|---:|---:|---:|
| 1 | 25,203 | 2.049 | 4.434 |
| 2 | 25,507 | 2.055 | 4.246 |
| 3 | 26,282 | 2.017 | 3.896 |

### F00 input and replay evidence

On the unchanged 69121bb game build, the input probe in a fresh Anatomy drill took 3.32 seconds through export. Expected a valid hit, a blocked shot and a fired miss. X11 events produced three presses. A chest contact dealt 25 and left 75 HP with 11 rounds. Cooldown rejected the next press. A mouse turn followed by a surface hit left 10 rounds. V selected third person and W changed position. F8 exported 47 events. The evaluator and explicit action assertions passed. Repeated successfully on a separately prepared runtime after correcting the APT configuration syntax. Rejected presses have a press number but no attack ID by design. No new telemetry was necessary.

Observed the rendered Anatomy HUD, Glock and chest contact, and the two alerted infected in Listeners. Both E01 replays collected three cells and won. Fight took two shots with one kill, evade zero shots with zero kills. The 65 range, 23 extraction, six launcher and 28 workspace checks passed. Negative controls included preservation of an existing runtime and rejection of the faulty Vulkan presentation path. Human feel, physical audio, native display pacing, third-person grip and slide motion remain open. Recheck after changes to the GPU, driver, container, game or virtual display.

### VNC feasibility · 2027-01-01 UTC

Question — can a viewer operate the existing NVIDIA range without changing the renderer? Compared [TigerVNC display sharing](https://tigervnc.org/doc/x0vncserver.html), [TurboVNC integration](https://www.turbovnc.org/About/Features), [Selkies NVIDIA requirements](https://github.com/selkies-project/selkies/blob/main/docs/components/desktop-image.md) and [noVNC browser transport](https://github.com/novnc/noVNC). TigerVNC requires the fewest changes here. TurboVNC is a candidate for a separate desktop. Browser transport and relative aim still require tests.

One-off probe on 6839b57 with Debian 13 signed tigervnc-scraping-server 1.15.0 and libxdamage1 extracted privately. Retained the NVIDIA OpenGL display. Attached X0tigervnc to that isolated Xvfb display with TCP disabled via `-rfbport -1` and a Unix socket in a mode 0700 directory. A local RFB 3.8 client negotiated 1280 × 720 and read a nonuniform 1280 × 51 rectangle. Send V then F8 through RFB and compare the exported state history. Observed first to third person and a fresh ZIP. Server stopped. No public listener or persistent service. This verifies local transport and keyboard only. Next test a full frame, pointer lock across repeated turns, latency and authenticated reconnect on a protected viewer path.

The Selkies NVIDIA route documents a dependency on /dev/nvidia-modeset. This environment exposes neither that node nor /dev/dri. That is a plausible Vulkan blocker, pending a matched host comparison. VNC sharing leaves rendering unchanged.

### Display review

2027-01-01 UTC, base 728f932, [R004 assessment](../research/sources/R004.md). Kernel module nvidia_modeset reported live. Neither /dev/nvidia-modeset nor /dev/dri was visible. No Docker socket, Docker or Podman CLI here. Host node existence remains unknown. In a separate host-managed test instance, verify the host device, request graphics and display capabilities alongside existing capabilities and verify the exposed node. Keep Xvfb unchanged for the first Vulkan retry. Check actual frames and errors before varying the X server. Preserve the working OpenGL lab.

Repeated the private RFB probe with all 19 raw rectangles in the first update totaling 921,600 pixels. In fresh Anatomy sessions send 100 events spaced about 50 ms apart, wait 400 ms and export with F8. Sum wrapped differences of atan2(aim.x, -aim.z) from movement samples and divide by 2π. X11 relative +80 pixels per event at 0.0024 rad/pixel yielded 3.056 turns as predicted. Repeated RFB absolute (720,360) yielded an estimated 7.502 turns. This is a different stimulus. Sampling can alias fast turns. Measure window origin and actual recenter point before attempting equivalent offsets. Real viewer pointer lock, latency and reconnect remain unverified. Both servers stopped.

Repeated the Crossing benchmark without concurrent agent tests or downloads. Shared host activity unknown. Same warmup, settings and sample lengths. Median / p95 in milliseconds were 1.939 / 3.685, 2.027 / 4.339 and 2.025 / 4.185. Results overlap the earlier range. No causal performance change established.

**Correction to the fast mouse estimate.** [R005 slow controls](../research/sources/R005.md) show that 7.502 sampled turns cannot measure actual fast rotation. Both sides of center turned the same way. Use direct X11 for aim tests pending a verified relative input viewer.

## Foundation and compact prop replay · 2027-01-02

Use the same private lab and Godot 4.8. Run these separately from root. Each opens its own private X11 display, verifies the NVIDIA renderer, and saves local artifacts under .verification/graphics. To select the supplied compact file explicitly set `GLOCK_GLB="$PWD/experiments/compact-prop_38.glb"` for the command. The lab falls back to the identical local preview if present.

| Argument to `bash _tools/gpu_lab.sh` | What is verified |
|---|---|
| controls | X11 RMB aim and fire, swap during reload, C and Z, V, H, E and G, gate, one complete incoming strike and F8 across six drill IDs. The log confirms the aim, one interrupted reload, posture requests, a drop, a gate change and one wound. |
| prop | Fixed-step state and visual comparisons, shot/click counters, grip and centre projection, lock, cancellation and fresh report. Inspect saved frames separately. |
| mix | Capture the game output bus for a live shot and six feedback cues. Check signal, peaks and dropped frames. |
| sweep | Check the high miss and low follow-up in both views. Save two warning frames and validate the private report. Automated attempts do not count toward player progress. |
| circuit | 18 routes over three render caps with 60 Hz physics, two variants per cap, matched positions and outcomes, three F8 reports. Allow about three minutes. |

[Field sheet and pacing](../experiments/e02-range/foundation.md) · [Compact prop evidence](../experiments/compact-prop-plan.md) · [Player review](../experiments/e02-range/foundation.md#player-pass). Physical audio, relative motion through a remote viewer and player judgment remain separate.

## Navigation and awareness · 2027-01-02

Run `bash _tools/gpu_lab.sh perception` for the sense controls or `bash _tools/gpu_lab.sh navigation` for the obstructed Solo comparison and F8 analysis. [Experiment record](../experiments/awareness-navigation.md) separates these graphical runs from the isolated headless crowd and vertical trials.
