# Range field sheet · 2027-01-02

[Plan](../foundation-plan.md) · [Run and review](../../analysis/CONTEXT.md)

**Prediction.** The same deliberate input produces a predictable contact, denial or escape across views. A player should be able to name the cue and repeat an escape. Human review pending. Baseline main 72827f0, Linux Godot 4.8, 78 range and 23 extraction checks passed. Baseline only offered keys 1–5, no carry test, no single observer or combined route. Keep E01 separate. Use these provisional rules to compare changes.

| Trial | Setup and control | Expected result and tolerance |
|---|---|---|
| F03 | 6, eight spokes, accelerate, brake, reverse, turn, pause, release and T | Ground speed 5.3 / 2.4 / 1.45 m/s within 0.03 at steady speed, Shift 8 standing. Instant posture changes on floor. Reject jumping and Q while low, airborne or dashing. Q from rest goes forward. No extra charge. |
| F04 | 6, travel toward paired gates from either side, try diagonal, sprint and Q | 1.4 m opening admits all, 0.50 stops all. Bevelled 0.18 m step and 20° slope admit, vertical 1.2 m and 65° face stop ordinary travel. No step sound with less than 0.75 m accumulated grounded travel. |
| F05 | 7, V then fire across the lip, sidestep and re-aim. Compare C/Z and both cameras near a wall | Shoulder view sees the target. Blocked round spends one with zero damage. Clear shot damages. Switching preserves heading, stance and ammo. |
| F06 | H overlay, 1 and 2, compare rig centres through movement and gap | 19 boxes per rig, blue anatomical left, orange right. Each contact accounts for actual HP loss. Trainers award zero kills. |
| F07–08 | Compare trainer and compact file with RMB, hold fire, empty, R then F, retry, T | One shot per accepted press. Empty lock, no dry shot, no transfer on interruption. Separate copies plus reserve plus fired rounds balance with explicit additions. |
| F09 | 7, walk to teal and gold tokens, E take, repeat E, G drop, recover at doorway | Within 2 m horizontally and clear line from body. A token keeps its ID until reset. Gold transfers at most six rounds once up to reserve cap. T returns tokens without replacing spent ammo. |
| F10–11 | 8, step into sight, break contact, use sound and shut/reopen gate | 18 m and 120° field, 1.25 m near override still needs a clear ray. Walk 7 m, sprint 14 m, shot 34 m, cover ×0.68. Search after 0.45 s, expire by 22 s. At most four blocked path retries per second. |
| F12–13 | Stand through warning then evade, lower posture, block, interrupt, reset | 0.65 s tell, 0.23 s high sweep, 1.5 s recovery. One wound per intersecting strike. Lethal hit cancels attack and awards once. Two hits to same leg slow only that life. |
| F14 | 9, compare cues, approach doorway, injure one, retire and retry | Separate life, memory, strike, HP and credit for both observers. |
| F15 | 0, low passage, use, switch, shoot or stay silent, evade and reset | Three repeats per branch at each cap of 30, 60 and 120 with 60 Hz physics. Compare discrete outcomes exactly and final positions within 0.10 m. Measure frame intervals independently. |

## Run record

**F03–09, working tree from 72827f0.** [Automated cases](../e01-survival-loop/game/range/foundation_test.gd) via `bash play.sh --range-test` use fixed 60 Hz physics. 342 checks passed with proxy and compact GLB. Standing, crouched and prone steady speeds, reverse, brake, jumps, dash, gate, step and slope controls, wall push, rig queries, shoulder lip, ammo and token checks reproduced. A small vertical seam stopped prone travel. Lengthening the bevel fixed it. Reloading prone previously replaced the standing collider. Added a regression case. Four earlier F8 archives still pass. Human timing and presentation pending. F07 detailed presentation follows the combined course.
