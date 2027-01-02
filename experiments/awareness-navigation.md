# Zombie awareness and navigation · F10–15

2027-01-02 UTC · Codex · baseline 430a88d · Godot 4.8 Standard, Linux x86-64. [Research notes](../research/sources/R006.md) · [Detection rules](e02-range/foundation.md#zombie-detection) · [Foundation](foundation-plan.md) · [Tool routing](../_shared/execution-routing.md) · [Verification](../_shared/tool-verification.md)

**Hypothesis.** An infected that hears a sound behind unfamiliar furniture can reach the remembered point without reading the concealed player's new position. A single closed passage must remain impassable. Test the flat hall before a separate elevation and crowd experiment. Owner feedback on predictability remains open.

## Decision flow

```mermaid
flowchart TD
 A[Reproduce one stimulus and record observer] --> B{Permitted cue and correct memory?}
 B -- No --> C[Isolate cone, region, cover, sun, noise and timers]
 C --> A
 B -- Yes --> D{Path has body clearance?}
 D -- No --> E[Inspect inflated cells, closed gates and unreachable goal]
 D -- Yes --> F{Physical movement advances?}
 F -- No --> G[Trace collision or stall and bound retries]
 G --> E
 E --> H{Reachable after environment change?}
 H -- Yes --> D
 H -- No --> I[Preserve last known point and check search expiry]
 F -- Yes --> J[Require fresh body sight before attack]
 J --> K[Reset, replay both views and validate F8]
 K --> L{Does the route require elevation or crowds?}
 L -- Yes --> M[Bake isolated surface, then test agent and avoidance separately]
 L -- No --> N[Retain passing flat route]
 M --> O[Compare against controls before adoption]
```

## Phases and stop conditions

| Phase | Work and contrast | Gate |
|---|---|---|
| A · awareness | Repeat F10 across the 120° cone, rear proximity, stances, individual corners, shade, projected shadows, steps, blocked sound, memory, scan and timeout. Move a concealed player after a sound. | No live position update from a hidden silent target. No strike on memory alone. Keep the supplied close-range retention rule. |
| B · flat movement | In Solo, place an infected at z=2 and the player at z=8. Compare clear travel with a 3 × 2.4 × 0.6 m obstacle at z=4. Check an impassable gap and a reopened gate. | Reach a valid close warning within 12 s for a passable route. Never cross a solid. Bound retries and emit actionable F8 evidence. |
| C · vertical prototype | Bake synthetic floor, obstacle, ramp and landing. Compare reachable and disconnected destinations. | Wait for map synchronization. Require a path to the correct elevation and measured body arrival before claiming traversal. |
| D · crowds | Match avoidance off/on at 1, 4 and 12 movers with the same start and goal pairs. | Compare arrivals, minimum spacing, contacts and timeouts. Retain the simpler route where avoidance fails or adds no benefit. |
| E · regressions | Run both weapon variants, extraction, launcher, tool tests, perception, graphics replays and private report validation. | Distinguish automated evidence from player checks, physical listening and hardware outside this machine. |

## Technology decisions

The installed engine contains the relevant classes. No separate package, subscription, plugin or privileged install is required. The [Godot license](https://godotengine.org/license/) covers the engine. Preserve required notices for distribution. The custom logic belongs to this checkout. Evaluate through the [registry](../_tools/registry.json).

| ID | Capability and primary reference | Local decision to test |
|---|---|---|
| 01 | [AStarGrid2D](https://docs.godotengine.org/en/stable/classes/class_astargrid2d.html) | Project X/Z to a bounded grid, mark solids and prohibit diagonal corner cuts. |
| 02 | [3D physics](https://docs.godotengine.org/en/stable/classes/class_physicsserver3d.html) | Keep current backend and collision layers. Compare free travel and solid contact. |
| 03 | [move_and_collide](https://docs.godotengine.org/en/stable/classes/class_physicsbody3d.html) | Sweep a physical body for each commanded displacement. Check its actual position. |
| 04 | [Ray queries](https://docs.godotengine.org/en/stable/classes/class_physicsdirectspacestate3d.html) | Preserve region and shadow tests. Ray clearance alone cannot guarantee body clearance. |
| 05 | Obstacle inflation | Expand solid footprints by the actor clearance. Test a narrow gap and a normal opening. |
| 06 | Stall detection | Measure progress only during intentional travel. Exclude scanning, windup, pause and recovery. |
| 07 | Diagnostic logging | Correlate sensory evidence, planned waypoint, actual position and recovery per observer. |
| 08 | [NavigationMesh](https://docs.godotengine.org/en/stable/classes/class_navigationmesh.html) and [region baking](https://docs.godotengine.org/en/stable/classes/class_navigationregion3d.html) | Compare vertical surfaces in isolation. Rebuild after geometry changes. |
| 09 | [NavigationAgent3D](https://docs.godotengine.org/en/stable/classes/class_navigationagent3d.html) | Advance the path in physics, drive the body separately and measure final distance. |
| 10 | [RVO avoidance](https://docs.godotengine.org/en/stable/tutorials/navigation/navigation_using_navigationagents.html) | Apply the computed velocity with collision checks. Test opposing traffic and avoid assuming a crowd guarantee. |

## Baseline

The unchanged range used three clearance rays, authored corner coordinates and direct position updates. Extraction used local probes and sliding motion. A sound at (0, 0, 8) produced a warning in the clear after eight plans. With the extra obstacle, 45 plans in 12 s left the infected near (−0.27, 0, 1.10) with the correct goal and zero warnings. This reproduced a route failure independent of awareness.

## Results and adoption

2027-01-02 UTC · working tree from 2136ed0 · Codex · Linux 4.8 Standard · [Additional references](../research/sources/R007.md) · [Add-on trials and pins](../_tools/verification/navigation-addons.md).

**A and B · Adopt in the range.** [Flat routing](e01-survival-loop/game/scripts/flat_route.gd) now serves Listeners, Solo, Pair and Circuit. The planner takes the observer's remembered point. Every new plan samples layer 1 static boxes. A clear body sweep and clearance test permit a direct leg. Otherwise 0.25 m X/Z cells, 0.38 m inflated bounds, diagonal restrictions and a second clearance check protect the smoothed waypoint. A 0.36 m radius hull moves through Godot physics. Pair coordination remains local. Extraction retains its separate sliding chasers and shares the existing senses. No grid projection onto stairs.

Intentional travel of less than 0.08 m in 0.45 s starts a stall. Replans normally wait 0.26 s, backing off to one second while blocked. Scan, attack and idle do not start a stall. F8 records observer, last goal, position, waypoint or unreachable result, plan number, cause, stall and resumed movement. The evaluator checks observer and attempt continuity. Losing a target or ending a drill can end a blocked attempt without recovery.

| [Solo replay](e01-survival-loop/game/range/navigation_test.gd) | Result |
|---|---|
| Clear control | Warning after 114 ticks (1.90 s), 8 plans |
| Extra obstacle | Warning after 179 ticks (2.98 s), 12 plans, no wall crossing |
| Gate closed, silent displacement, pause, reopen | Old goal preserved, no attack, one stall then one recovery. Fresh attempt cleared state. |
| 0.55 m vs 1.4 m opening | Swept hull and grid agreed on blocked vs clear |
| Live F8 from NVIDIA | 15 direct, 7 grid and 11 unreachable plans. One stall and one resume passed correlation checks. |

A shortcut initially shaved the required Pair doorway clearance. The planner now checks inflated bounds even on a direct segment. The two-actor doorway regression and both low attacks passed. Limits include conservative bounds on rotated boxes, one hall floor and a small number of actors. Profile obstacle collection before scaling. The new obstacle is an automated fixture. It does not change the playable spawn layout.

**C and D · Keep isolated.** [Navigation lab](../_tools/navigation_lab.gd) bakes colliders into 32 polygons, routes around a crate, moves a capsule up a ramp to a 2 m landing and rejects a disconnected island. Empty paths during early trials exposed registration timing. The test now sets synchronous updates before assigning the mesh to a fresh region and checks bounds and destination after synchronization. Do not force a bake every frame. An early 12-actor run finished 11 by 11 seconds. The final lab reports late actors at 11 s and fails after 15 s. All five final repeats finished within the original 11 s as well. The test records physics ticks at 60 Hz, not machine performance.

| Offset opposing traffic | Without avoidance | With avoidance |
|---|---|---|
| 1 | 393 ticks, zero contacts | 394 ticks, zero contacts |
| 4 | 415 ticks, 103 contact reports | 424–557 ticks, zero contact reports |
| 12 | 473–474 ticks, 604–624 contact reports | 512–652 ticks, zero contact reports, minimum center separation 0.717–0.755 m |

All 17 checks passed in each final repeat. Contacts count reported body collisions, including repeated frames. Timing varies. Enable avoidance only in the lab until a real bottleneck requires it. The ramp trial tests physical elevation changes. The crowd tests use a flat surface and offset paths. Stairs, stacked floors, moving vehicles and dense doorway traffic remain unverified.

**E · Regression evidence.** Trainer 939, compact 964, extraction 24, launcher 6, tool checks 43. The two range suites each include 96 perception and 15 navigation checks. NVIDIA replays covered navigation with export (16), perception (96), F00 input, F01 clearance (19/19), F02 crawl (14/14), controls, low sweep (67), compact presentation (114), audio mix, both extraction outcomes and 18 matched Circuit routes at 30/60/120 FPS caps. Audio used the dummy driver. A fixed-step combat replay sometimes exited with active WAV references. Stopping and releasing voices and draining the replay removed the warning in five successive verbose runs. No human action credited. G06 grip, aim and speaker review remain open.

## Reproduce and extend

From the checkout with Godot 4.8 on PATH, run the relevant controls. Keep private ZIPs and imported assets out of commits.

```bash
bash play.sh --range-test
bash play.sh --test
godot --headless --fixed-fps 60 --path experiments/e01-survival-loop/game --script "$PWD/_tools/navigation_lab.gd"
bash _tools/gpu_lab.sh perception
bash _tools/gpu_lab.sh navigation
bash _tools/gpu_lab.sh circuit
python3 _tools/evaluate_logs.py --progress
```

For the compact variant set `GLOCK_GLB` to the private model before launching the range suite. See [graphics setup](../setup/graphics.md) for the private NVIDIA prerequisite. Revert the range controller and planner together with their launcher tests to return to the previous route. No save conversion. The optional lab and plugins can be removed independently.

**Next playable review.** Choose 8, immediately close B and press N. Pause once during investigation. Open B again after several seconds and watch for approach. Save F8. In 9, compare two observers after a single shot, then close the gate before either occupies it. Inspect the last cue separately from route selection and actual motion. Repeat with a silent attempt in a fresh drill. A shadow, visible limb or footstep can legitimately change the destination. Nearby confirmed contact can persist per the current rule.

**Future comparisons.** Change one variable at a time and retain the current scene as the control.

1. A furnished room with two doorway widths and an independent decoy noise. Measure false coordinate updates, time without progress and whether the cue ever grants a strike through cover. Reject any hidden tracking or out-of-order stimulus.
2. A staircase and stacked landing with identical X/Z but distinct heights. Test a closed and open doorway. Promote the baked path only after actual arrivals on the correct floor, collision-free descent, reset and an export test.
3. A parked van, then a moving obstruction. Compare 1, 4 and 12 bodies in a doorway with avoidance off/on. Record completions, contacts, stuck time, retries and frame-time percentiles before attempting a larger group.
4. If player evidence calls for changing awareness, compare close-contact expiration against retained memory in the same silent hiding spot. Separately trial surface noise, partial exposure weighting and artificial lighting. Preserve the original thresholds until a comparison is accepted. Scent, weather, equipment, communication and stealth rankings remain design proposals.
