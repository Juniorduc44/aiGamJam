# G01.2 frame · VR assessment
2027-01-02 · experimental · historical agent-only assessment under VR 0.1. **Superseded for current acceptance:** the owner reported insufficient visible progress, R2 is not confirmed under VR 0.2. See [G01.3 plan](realism-progress-plan.md).
[Standard VR 0.1](../../quality/visual-realism.md) · [Studio](CONTEXT.md)

**Target R3; self-assessed earned R2 (preliminary, not owner certified).** Scope: original nonfunctional game display shell exterior, at normal isolated studio viewing distance. Reference: owner-supplied exterior photo, visual cues only. No calibrated matched views, exact physical geometry, or functional accuracy claimed.

Baseline G01.1: recognizable outline and smooth contours, but uniform high-frequency grain and a nearly indistinguishable grip region. Revised: multi-scale continuous noise with distance-aware filtering, distinct textured grip finish, subtle roughness variation, nonmetallic material and restrained shading-relief. Geometry and other 41 part definitions unchanged.

| Gate | Result | Observation |
|---|---|---|
| VR01 | PASS | Runtime isolated frame visible; scope recorded |
| VR02 | PASS | Recognizable visual silhouette on both sides |
| VR03 | PASS | Major exterior visual regions are present as display art |
| VR04 | PASS | Body and darker tactile panel have distinct finishes |
| VR05 | PASS | Continuous main contour reads at normal studio distance |
| VR06 | PASS | Primary detail is legible in side and oblique views; revised grain does not dominate as before |
| VR07 | FAIL | Close views expose planar proxies, artificial panel boundary, jagged decorative edges and broad highlights; no claim of photorealism |
| VR08 | NOT_TESTED | Only one studio lighting rig; orbit views are not a second light setup |
| VR09 | NOT_TESTED | No independent matched-reference acceptance |
| VR10 | NOT_TESTED | No independent alternate-light review |

## Evidence
Godot 4.8, 1280×720, X11 software OpenGL; capture script [record.gd](game/record.gd). Same studio lighting and side framing for before and after. Additional angles intentionally test where detail fails, rather than hiding deficiencies. [Before](views/frame-before.png) · [After](views/frame.png) · [Opposite](views/frame-opposite.png) · [Oblique](views/frame-oblique.png) · [Nearer view](views/frame-close.png).

![Before](views/frame-before.png)
![After](views/frame.png)
![Oblique](views/frame-oblique.png)

Separate checks: 42 parts, 761,788 mesh triangles including instances (unchanged total; not a frame-only polygon count). Headless studio selection/motion and character regression passed. Graphical render endpoints byte-identical. GPU performance, moving-camera aliasing, runtime budget and local owner judgment not verified. Next: owner review the frame appearance; if desired, improve purely artistic shading and edge continuity, then capture alternate neutral lighting and reassess R3. No other piece is being graded by this study.
