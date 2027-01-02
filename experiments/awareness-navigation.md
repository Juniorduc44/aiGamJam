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
