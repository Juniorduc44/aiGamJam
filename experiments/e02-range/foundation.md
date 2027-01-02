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
| F10–11 | 8, step into sight, break contact, use sound and shut/reopen gate | [Zombie detection](#zombie-detection) covers stance, lighting, hearing and memory. At most four blocked path retries per second. |
| F12–13 | Stand through warning then evade, lower posture, block, interrupt, reset | 0.65 s tell, 0.23 s high sweep, 1.5 s recovery. One wound per intersecting strike. Lethal hit cancels attack and awards once. Two hits to same leg slow only that life. |
| F14 | 9, compare cues, approach doorway, injure one, retire and retry | Separate life, memory, strike, HP and credit for both observers. |
| F15 | 0, low passage, use, switch, shoot or stay silent, evade and reset | Three repeats per branch at each cap of 30, 60 and 120 with 60 Hz physics. Compare discrete outcomes exactly and final positions within 0.10 m. Measure frame intervals independently. |

## Run record

**F03–09, working tree from 72827f0.** [Automated cases](../e01-survival-loop/game/range/foundation_test.gd) via `bash play.sh --range-test` use fixed 60 Hz physics. 342 checks passed with proxy and compact GLB. Standing, crouched and prone steady speeds, reverse, brake, jumps, dash, gate, step and slope controls, wall push, rig queries, shoulder lip, ammo and token checks reproduced. A small vertical seam stopped prone travel. Lengthening the bevel fixed it. Reloading prone previously replaced the standing collider. Added a regression case. Four earlier F8 archives still pass. Human timing and presentation pending. F07 detailed presentation follows the combined course.

## Player pass
Use the [running checklist](../../analysis/player-progress.md). The order below is optional. F8 updates logs/playtest-progress.md when launched from the workspace root.

Run `bash play.sh`. Esc shows the field guide. Resume with Esc before choosing a number. T repeats the drill. F8 once at the end is enough for one session. F9 opens the private folder.

1. On **5**, tap Z and crawl under orange. Stop halfway. Try Z, then C. Exit and tap Z while still prone. These two direct rises are the only missing actions from the earlier owner run.
2. On **6**, follow the outer left and right lanes, testing C, Z, Shift, Space and Q. Try H and V. Check for a stuck camera, hands or feet.
3. On **7**, try the shoulder shot over the lip, then walk around it and re-aim. Collect and drop both tokens with E and G. Swap during reload with F.
4. On **8**, close the gate with B and make a sound with N. Reopen it. Take a hit, then retry and dash sideways with Q when WINDUP appears. Repeat on **9**, compare both IDs and shoot one during the warning.
5. On **0**, crawl through, stand with Z, take the tag with E and switch with V. Aim over cover, fire and step right. Dash sideways at WINDUP. Retry without firing. Predict the cue before each dodge. Save with F8. Describe any unexpected behavior, especially the warning, camera and feel.

## Observer evidence

Working tree from 839c561. The [suite](../e01-survival-loop/game/range/foundation_test.gd) now passes 484 checks. Added reverse and diagonal doorway crossings, landings, a held trigger and airborne region checks. Moving the course to the outer lanes removed a divider overlap in the original backward start. F10–14 cover near/far, an exposed limb, both legs, expiry, gate retry, blocked and missed strikes, simultaneous contacts, interrupted attacks, retirement and fresh lives. Moving sideways from a cramped booth was insufficient to dodge. In open space an 18-tick sidestep evades the warning. A standing hit landed on the left upper arm. Crouching took a head hit. **REVIEW** going prone avoids the high swing indefinitely. The later F12 follow-up adds a low swing to Solo and Pair. Route planning uses measured hall corners, with no general navigation or crowd solver. Contact and fall state are checked independently.

Use `bash _tools/gpu_lab.sh circuit` on the [private display](../../setup/graphics.md) to reproduce the [matched route](../e01-survival-loop/game/range/circuit.gd). Wall time from script initialization to first frame excludes engine startup. Per-run timing uses rendered frame intervals. These include virtual display overhead. The unfired route still produces footsteps. Neither route asserts a stealth win.

**F15 · NVIDIA RTX 4090 Laptop, OpenGL Compatibility, 1280×720, compact prop.** Six runs per cap, about 52 seconds per cap. All 18 outcomes matched within each branch. Armed spent one round against cover, 122 ticks to warning from the end of the sidestep. Unfired spent zero, 131 ticks. Both finished with 100 HP in recovery. All three F8 reports passed with six evades each. Initial wrapper expected 37 assertions, exit 1 despite 38/38 passing including ZIP save per cap. Replaced the brittle total with comparisons of results and positions across caps. Rechecked saved output.

| Cap | First frame ms | Measured FPS range | Median ms range | p95 ms range |
|---|---|---|---|---|
| 30 | 467 | 30.03–30.11 | 33.22–33.34 | 36.06–38.12 |
| 60 | 465 | 60.06–60.13 | 16.59–16.74 | 18.45–20.25 |
| 120 | 618 | 119.97–120.17 | 8.26–8.32 | 10.62–11.11 |

Human review is pending for all new drills. Machine coverage does not exhaust every approach angle, frame, pose combination, limb silhouette or manual visual judgment. Restore the previous checkpoint for comparison in a separate checkout. No save format changed.

## Regression follow-up · 2027-01-02

On 4e87540 plus local corrections the graphical E01 fight replay reached only two cells. The shared controller's new vector acceleration changed the route. Restored E01 axis acceleration, kept vector acceleration in the range and retried the same replay. Combat won all three cells in 13.18 simulation seconds with two shots, evasion won in 12.38 with none. E01 capture and all 23 smoke checks passed.

Added camera probes near the side wall and under both roofs. The rear spring arm now gets a lateral clearance check for its pivot. The N test sound reaches 22 m before the cover multiplier so it can be heard from spawn through the closed gate. A remembered coordinate at the origin is now a valid goal. The [range suite](../e01-survival-loop/game/play.sh) passed with both visuals. Each run included 502 foundation and 11 circuit checks, plus 78 range and 79 prop checks for the trainer or 79 range and 97 prop checks for the supplied GLB. Both headless variants reproduced the earlier circuit ticks and endpoints. The [NVIDIA replay](../../setup/graphics.md#foundation-and-compact-prop-replay--2027-01-02) covered mouse aim, reload cancellation, a pickup, a drop, a gate change and an incoming strike in one report. Six launcher and 34 tool tests passed. Four newly generated reports across two sessions and four earlier owner sessions passed consistency checks. No additional owner trial inferred.

## Final automated review · 2027-01-02

Playable revision fb1593c, followed by test and documentation changes only. Godot 4.8 Linux. The [expanded tests](../e01-survival-loop/game/range/foundation_test.gd) include 1.99 m versus 2.01 m reach, a blocked drop, mid-dash reset, low ceiling actions and an empty-lock and reload sequence in all six pose and camera combinations. Explicit test fixtures set initial magazine contents. Run from root.

| Command | Observed result |
|---|---|
| `bash play.sh --range-test` | Trainer 78 range, 560 foundation, 79 presentation, 11 circuit. 728 total. |
| `GLOCK_GLB="$PWD/experiments/compact-prop_38.glb" bash play.sh --range-test` | Local compact 79 range, 566 foundation, 97 presentation, 11 circuit. 753 total. |
| `bash _tools/gpu_lab.sh input`, then clearance, crawl, controls and prop separately | X11 baseline, 19/19, 14/14, physical key bindings on the virtual display, 115 prop checks. Valid F8 exports. |
| `bash play.sh --test`, then GPU lab fight and evade | 23 passed and both three-cell wins. |

### Remaining observations

- F03–06 cover representative directions, legal and rejected actions, region centres and camera positions. No continuous guarantee at every seam or extreme joint angle. H shows collision boxes against approximate visible shapes. Repeat posture and turning near the side walls.
- F07–09 cover the trainer, local compact, interrupted reloads, partial reserve and single-item transfers. Judge the hand, sight and reload by playing. Pickup focus selects the nearest unobstructed item. This is a two-token experiment with no inventory persistence.
- F10–14 exercise sight, hearing, expiry, impairment, strikes, fresh lives and the shared doorway. A high attack cannot threaten a prone player. Solo and Pair add the low follow-up below. The simple turn-and-fall animation has no collision response. No general navigation guarantee outside this hall.
- F15 still needs the player to predict a warning and intentionally repeat the escape. A scripted win cannot answer that question.

### Final F15 repeat

All 18 routes matched the earlier outcomes on the same 1280×720 NVIDIA setup. Three runs per branch per cap, 60 Hz physics. Each cap passed 38 checks and one F8 evaluation. The launcher returned success. Timings include the virtual display and normal local workload. These are observed ranges across six runs per cap.

| Cap | First frame ms | FPS | Median ms | p95 ms |
|---|---|---|---|---|
| 30 | 487 | 30.03–30.08 | 33.21–33.32 | 36.13–37.62 |
| 60 | 492 | 60.06–60.15 | 16.65–16.69 | 17.76–19.47 |
| 120 | 497 | 119.82–120.19 | 8.24–8.34 | 10.78–11.66 |

## F12 follow-up · prone and repeated attacks

Prediction for X12 and X13 on 94115b3. A player who drops under a committed high strike should avoid it. Remaining prone and visible throughout recovery should invite a clearly signaled low follow-up on 8 and 9. Preserve Listeners as the high-only comparison. Keep this experiment local to the range. Use a provisional 1.15 second warning so a sideways crawl can clear a narrower sweep. Require exactly one 15 HP wound when stationary and zero after moving clear, placing cover, interrupting or resetting. Verify in both views. No change to extraction.

**Player trial, any time.** In **8 Solo**, step forward out of the starting booth so there is space on either side. Wait for WINDUP, then tap Z. Stay prone for the next warning. On one attempt wait for contact. On another, hold A or D immediately on LOW SWEEP. Press F8 whenever convenient. The three observations also count in **9 Pair**. Keep **3 Listeners** as the original high-only control.

**2027-01-02 result.** Baseline 94115b3, 290 physics ticks after the first warning. Standing fell to 70 HP while staying prone left 100 HP. With the follow-up in Solo the stationary prone player reached 85 HP. The high attack still passes above a player who goes prone in time. Each infected separately tracks a visible prone miss within 1.65 m. Losing sight, standing up or leaving that range before commitment clears the follow-up. The next low attack has a 1.15 s tell, a narrower arc and the original 1.5 s recovery. Once committed, its height and heading stay fixed. No changes to the combined circuit attack or extraction rules.

[Checks](../e01-survival-loop/game/range/sweep_test.gd) passed 64 headless assertions and 67 on the virtual NVIDIA display after adding retirement checks in both views. They cover both cameras, left and right escapes, one wound, cover, lethal interruption, reset, independent actors and the high-only control. The first prone view was crowded against the attacker's knees. Moving the first-person prone camera back 0.54 m in the range made the nearby pose and pistol visible. The overlay calls out the sweep in both views. The F8 report matched all three action types, with lab credit excluded. The arm pose and sweep are approximations. Review warning clarity and camera feel before any larger adoption.

## Zombie detection

2027-01-02 · F10–12 · REVIEW. Implemented the owner's Alder House v0.8.1i parameter sheet independently in [shared senses](../e01-survival-loop/game/scripts/senses.gd). Baseline ac3f065 used one visual range and recognition speed in the hall. Extraction always knew the target. The same rules now drive both. The range samples 19 animated collision boxes. Extraction uses seven model boxes and its existing standing controls.

| Initial exposure | Range | Awareness per second | Noise radius |
|---|---:|---:|---:|
| Standing, walk, sprint | 18 m | 230% | Quiet when still, 7 m walking, 14 m sprinting or dashing |
| Crouch | 13 m | 120% | 3.2 m |
| Prone, sunlit or crawling with daylight | 10.4 m | 75% | 1.4 m |
| Prone, stationary in full shade or no active sunlight | 8 m | 75% | 1.4 m when moving |

- Initial sight uses horizontal distance, ±60° and a facing exception at 1.25 m. Cover still applies. A clear center or one of eight transformed corners on any region gives the full posture rate. Recognition from zero takes 27, 50 or 80 ticks at 60 Hz. Lost evidence fades by 40 percentage points per second.
- Active directional sunlight uses rays from body-region centers. A visible projected patch on an upward-facing surface leads to suspicion at that patch. These samples approximate the rendered shadow. First-person bodies cast shadows. The current scenes use fixed lighting.
- Ground travel generates a step every 0.75 m. Obstructions multiply hearing radius by 0.68. A weaker sound cannot replace a stronger one for 0.25 s. A base radius of at least 30 m alerts immediately. Pistol 34 m and the range call 22 m are live. The table also defines knife 2 m, rifle 46 m, shotgun 42 m and training grenade 40 m for future emitters.
- Suspicion and search move at 1.5 m/s, pursuit at 2.7 m/s before injury. Confirmed sight bypasses the initial cone and range while visible. Near cover can retain the lock indefinitely without visual coordinate updates. Silent full cover beyond the current range breaks it after more than 0.45 s. Search scans for 3.2 s at the remembered point and ends by 22 s since loss. Rediscovery during a confirmed search restores alert. A new strike needs alert, a visible region and at most 0.85 m horizontal separation. The subsequent sweep still checks actual collision.
- Fixture changes keep the drills repeatable. The first Listener starts one metre farther back to clear the initial shadow. The Circuit lip is 2.10 m tall so an exposed head at spawn cannot start the pursuit early. The gate updates its collider on toggle. Pair steers into the doorway and separates near the player.

**Repeat** — Run `bash play.sh --range-test` and `bash _tools/gpu_lab.sh perception`. [96 checks](../e01-survival-loop/game/range/perception_test.gd) passed headlessly and on NVIDIA. Tests change the sun and use barriers to isolate a shadow, a corner, complete shade, blocked attacks and a lost target. Both extraction replays won. NVIDIA controls and sweep reports passed, including 29 instrumented windups. No human pass inferred.

**Player check** — In 8, close B immediately, use N and wait for search to expire. Repeat with a shot, reopen B, and compare standing against Z. On a separate attempt let sight reach full alert, close the gate and move quietly. Save with F8. Compare the remembered point with the last visible part or sound. If the gate is occupied, repeat earlier.
