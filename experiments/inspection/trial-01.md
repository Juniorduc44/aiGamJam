# Trial 01 · Working record

2027-01-02 UTC. User-requested Astra trial. Model effort selector, tokens and credit deltas are unavailable to the test harness. Start 07:28:45. Published base 46df51da05a0e27f8be2021dcb7a206faf5e9ae012f330e577adce86d15130fb. Local mirror 05000d837a2efb2186b86f9017fe82787b6c14cd.

## Before editing

The [control side](views/trial-base/side.png) has a hard rectangular rim. In the [oblique view](views/trial-base/angle.png) it reads like a separate flat plate. The supplied tabletop photo shows softer highlights and irregular texture across a continuous dark surface. It is a warm-lit photographic appearance reference for this review only. Perspective, light and unknown redistribution rights preclude using it as a calibrated comparator or publishing it here.

Prediction for pass01 — replacing the plate and planar shell with a continuous artistic surface will eliminate the rectangular highlight. A broad curved highlight should turn into the stippled area in both views. Finer texture should remain distinct. Reject a new distracting joint, obvious overlap, disappearing finish or changed studio settings. Use a solid nonfunctional proxy with no internal mechanism. Check other parts by regression and diff.

The pre-edit control ran in 22.3 s with 0 mean difference on all four views. Recovery files remain local in the ignored verification folder.

## Pass 01 · Correct before accepting

One joined display sculpt replaces the floating rim and flat slab. The inset finish is painted directly onto the sculpt. In the normal side and angled renders the plate border disappeared. The bright, square-looking grain in the angled render and a ripple across the top distract from that improvement. The first capture ran in 15.1 s, and the regression suite passed. Normalized mean absolute changes for side / reverse / angle / near were 0.0184808 / 0.0165066 / 0.0123726 / 0.0208299. These measure change only.

Correction prediction — steady the upper silhouette, reduce the strong fleck contrast, and use smooth object-space gradients for the fine relief to avoid blocky screen-space highlights. Keep the uninterrupted finish transition.

## Pass 02 · Candidate for review

The upper edge now holds a steadier highlight. Stippling follows the grip around the turn in the oblique view, with a softer transition and substantially less glitter than the [first angle](views/astra01/first-angle.png). The separate rectangular rim visible on the original body has gone. The new three-bar graphic is original decoration. The studio lighting, controls, fixed camera script and other 41 pieces remain unchanged.

![Matched side and angled views](views/astra01/comparison.jpg)

| View | Frozen control | First pass | Selected pass | 50/50 | Absolute difference | Mean absolute change |
|---|---|---|---|---|---|---|
| Side | [PNG](views/trial-base/side.png) | [PNG](views/astra01/first-side.png) | [PNG](views/astra01/side.png) | [Overlay](views/astra01/side-overlay.png) | [Diff](views/astra01/side-diff.png) | 0.0130847 |
| Angle | [PNG](views/trial-base/angle.png) | [PNG](views/astra01/first-angle.png) | [PNG](views/astra01/angle.png) | [Overlay](views/astra01/angle-overlay.png) | [Diff](views/astra01/angle-diff.png) | 0.00868362 |
| Reverse | [PNG](views/trial-base/reverse.png) | reviewed locally | [PNG](views/astra01/reverse.png) | local | local | 0.0112568 |
| Near | [PNG](views/trial-base/near.png) | reviewed locally | [PNG](views/astra01/near.png) | local | local | 0.0146841 |

Top row shows the side, bottom row the angle. Each row uses an identical crop for both versions. Left is control. First pass was rejected for specular breakup despite larger pixel differences.

## Verification and limits

| Check | Result |
|---|---|
| VR01–03 | Agent pass for the original display prop and its visual identity. |
| VR04–06 | Agent pass at normal isolation distance. Finish transitions, softened ridges and the broad sweep are visible in both views. The angled side stays dark. |
| VC01–06, VC08 | Photo reviewed for surface character only. Locked baseline, pre-edit prediction, iteration history and paired evidence recorded. No calibrated photo match. |
| VC07 | **Owner verdict pending. R2 candidate only.** |
| VR07–10 | Higher tiers deferred. Fine painted impressions look flat at grazing angles. No second lighting rig, calibrated comparison, temporal shimmer benchmark or independent review. |
| Scope | The loader replaces only the old frame-specific section. Shared helpers and build declarations are byte-identical. The [audit](art/audit.gd) reported matching non-frame geometry fingerprints on the original, candidate and replay. Headless mode may omit GPU instance buffers. |
| Replay | Starting with a clean clone and only the three art sources, the regenerated GLB, four control images and four candidate images matched byte for byte. Both regression suites passed. |
| Viewer | Real X11 events drove the existing launcher. F8 recorded just Frame visible, then changed yaw, pitch and zoom. Two spread and return cycles reached 42 and 20 visible entries respectively. The initial fixed-time probe sampled a transition. Polling through completion resolved this without changing game code. |
| Limits | Separate grip panels cover the sculpt when assembled. No edits to those pieces. Software OpenGL, no physical GPU or audio evaluation. X11 lacked VSync and the interactive preview fell back to dummy audio. |

2027-01-02 07:35:27 UTC ended the build and viewer tests, 6 min 42 s elapsed before packaging and publication. Timed captures for local control / first / corrected / replay control / replay candidate took 22.3 / 15.1 / 14.7 / 22.2 / 14.9 seconds. The successful live interaction probe took 73.8 seconds. These jobs overlapped other work. Exclusive active time, credits and token deltas are unavailable. Two art passes. No matched lower-effort run. The cost advantage remains unknown.

### Reproduction follow-up

The [SOP](frame-sop.md) and [one-command replay](art/replay.sh) reproduce the selected art revision. During automation a stale X display prevented launch. An inherited STUDIO_CAPTURE variable also caused a headless test to wait for drawing. The replay now clears unrelated capture settings and bounds test duration. A fresh authenticated display and corrected runner passed in 44.4 seconds including display startup. The regenerated comparison JPEG also matched byte for byte. Verification of the packaged replay completed at 07:40:04 UTC.
