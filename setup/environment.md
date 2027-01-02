# Browser target and environment

## Target from prior owner diagnostics

Pop!_OS 22.04 LTS, Intel Core i9-14900HX, about 62 GiB usable system RAM and NVIDIA GeForce RTX 4090 Laptop GPU with 16 GB VRAM, alongside integrated graphics. These are prior reports, not a current device probe. Native panel resolution, refresh rate, power mode and actual browser GPU are unconfirmed. Keep hardware details out of a public game bundle.

**Proposed comparison point** · 2560 × 1440 internal pixels at 60 frames per second. That leaves about 16.67 ms per displayed frame at 60 Hz. Record actual drawing buffer dimensions separately from CSS size and display scale. Do not multiply a 1440p target by device pixel ratio twice. Higher quality is welcome when measured headroom permits.

## Where this branch was prepared

On 2027-01-02 the remote development shell reported Debian 13 x86-64, Bash, Xeon Platinum 8573C, about 9.7 GiB available to the VM in total and 17 GiB disk free. Git 2.56.1, Python 3.12.16, Node 24.24.0, Godot 4.8 and Blender 4.3.2 were discoverable. No NVIDIA device or driver utility was visible. The local Chromium launcher lacked its browser binary. The separate cloud browser reported WebGL 2 unavailable on the reference site. Neither environment measures the owner's laptop.

With repository access and a shell, run `python3 _tools/workspace_check.py` and `python3 -m unittest discover -s _tools -p 'test_*.py'` from the root. No game engine, remote desktop, paid tool, external account or deployment is required for planning.

## Before measuring a build on the target

1. Record the build ID, browser version, OS, display mode, refresh rate and power profile. If available, run `nvidia-smi --query-gpu=name,driver_version,memory.total --format=csv` to check the installed GPU. Separately inspect the browser's graphics diagnostics for the active renderer and acceleration. A visible GPU does not prove that the browser selected it.
2. Use a local HTTP origin or HTTPS. Check WebGL 2 context creation and actual drawing. Treat WebGPU as an optional experiment. If acceleration is missing or software rendering is active, label the test as compatibility only. Keep raw machine reports in ignored `.verification/` locally.
3. Test at a fixed internal resolution first. Log any scaling or feature fallback. Keep the tab foregrounded. Recheck after browser, driver or power changes.

## Export comparison to run after design

| Candidate | Why try it | What to measure |
|---|---|---|
| Plain JavaScript and WebGL 2 | Minimal control with no engine package. Shader, animation and resource handling would require additional work. | Baseline delivery size, startup, draw and input. |
| JavaScript and [Three.js WebGLRenderer](https://threejs.org/docs/pages/WebGLRenderer.html) | Scene management and skeletal animation. Verify the [license](https://github.com/mrdoob/three.js/blob/dev/LICENSE) at the pinned revision and retain notices. | Compare the same camera, geometry, lighting and inputs, including bundle cost, shader stalls and iteration effort. |

Use a clean export folder containing only the entry page and its runtime dependencies. Serve it over loopback, then test in a clean browser profile with no developer server assumptions. Verify relative URLs, first frame, input, resize, tab return, audio unlock and helpful graphics failure messages. Record cold and warm load times, bytes, errors and frame timings for each candidate. No engine has passed this comparison yet. Revisit candidates if the agreed mechanic changes the workload.

Follow [setup](CONTEXT.md), [asset review](../quality/asset-refinement.md) and [release approval](../release/CONTEXT.md). Keep source, diagnostic records and private files outside any future site upload.

Follow the [measurement procedure](browser-quality.md) for target runs and [private demo delivery](../release/browser-demo.md) when a build exists.
