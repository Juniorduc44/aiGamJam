# Browser games · find and fix a fault

Begin with a failing scene, a fixed seed and a short input sequence. Save the failing trace. Pick the first matching symptom below. Keep every other setting fixed. After a repair, replay the original case and its opposite, then rerun the [browser workflow](browser-games.md). These procedures work offline against a local build. Use your engine's equivalent of each operation.

## Which system owns the symptom?

```mermaid
flowchart TD
 S[Reproduce in a clean production build] --> A{First visible error}
 A -->|Load or canvas| B[Inspect network and graphics context]
 A -->|Time or control| C[Trace input and simulation ticks]
 A -->|Agents| D[Separate route from steering and hit checks]
 A -->|Image or sound| E[Isolate light, pose, pass or listener]
 A -->|Hitch| F[Compare pixels, submissions and agents]
 B --> G[Replay the failed case and a control]
 C --> G
 D --> G
 E --> G
 F --> G
 G --> H{Both pass?}
 H -->|No| I[Undo the unsuccessful change and narrow the trace]
 I --> A
 H -->|Yes| J[Add regression and save paired evidence]
```

## Load or canvas

- **Works in development, blank after export.** Serve the built files via HTTP at the intended path. Reload with browser caching disabled. Inspect the first failed module, model, decoder or texture request. HTML returned for a module usually points to a missing file or an overbroad rewrite. Resolve asset URLs against the deployment base, check filename case, ensure the correct media type and retry at both the root and a nested URL.
- **Resources arrive, canvas stays black.** Record drawing-buffer dimensions, context creation result and shader compilation errors. Render a flat triangle with the same context. If invisible, restore a valid buffer size and viewport or activate the declared fallback. If visible, add camera, depth, scene geometry, then each render pass until it disappears. Test resize and, if supported, loss and restoration of the context. Rebuild lost GPU resources before resuming. A software or reduced path needs its own result.

## Time, input and sound

- **A game freezes after starting or resuming.** A queued animation callback may predate the last clock reset. If the time step is zero, dividing displacement by elapsed time yields a non-finite velocity. The first error may appear in positional audio even though movement caused it. Check the step, speed, camera and listener in that order. Skip nonpositive or non-finite simulation steps before consuming input. Continue drawing the current pose and scheduling callbacks. Run the [first-frame check](../_tools/browser_time_check.mjs) on a fresh game and after a pause, then play through the built browser export with sound enabled.

- **A pause moves the game or causes a leap on resume.** Log the tick, accumulator, transform, animation sample and cooldown at pause, during the hold and after resume. Advance gameplay only from the simulation clock. On resume reset the wall-clock origin so the held duration cannot become catch-up work. Keep UI events active. Gate every pause request centrally, including focus and pointer-lock changes. During a non-pausable transition, clear firing and movement inputs on focus loss without entering a paused state. Explicitly decide how a hidden tab affects the transition deadline.
- **Controls stick after a menu or focus change.** Trace key/button down, up, blur, visibility and lock changes. Clear transient held keys, button state and queued pointer deltas on loss of control. Reacquire lock from a user gesture. Ignore gameplay shortcuts while text composition or a text field owns input. Hold fire, switch away, release outside the tab, return and confirm no shot or movement until fresh input.
- **Audio plays through pause, reverses sides or stacks after restart.** Count active sources and listeners. Use a single listener aligned to the camera's world forward and up directions. Route spatial sounds through distance attenuation. Keep UI sounds separate if they must continue. Suspend game audio on pause and resume from a permitted gesture. Release ended nodes and stop old loops when restarting. A fixed source must swap sides after a half-turn, become quieter at distance and stay silent through pause. Check twice after restarting.

## Agents and contacts

- **Stops against a railing or hurts the player through cover.** Draw the collision hulls, intended route, agent centre, target and attack segment. Log the first tick when pursuit stops. If distance is the only stop condition, require both reach and an unobstructed attack segment. Repeat that test at damage time. Continue routing toward a reachable point when blocked. Test from both sides at less than attack range, then remove the obstacle. Damage must begin only after the path clears.
- **Clips a corner or oscillates.** Expand obstacles by actor radius for route construction. Validate each edge with the same swept body used by movement. Reject diagonals that cut a blocked corner. Advance a waypoint on reaching or passing its tolerance. If remaining route distance fails to decrease over a defined interval, invalidate the blocked edge and replan. Test mirrored turns, a gap just wider than the actor and one just narrower. The narrower gap must produce a detour or an explicit unreachable state. Never teleport through a wall to recover.
- **A crowd slows down or misses contacts.** Time route construction and neighbour queries independently. If many actors share a destination, compute a reverse distance field from the goal. Refresh on relevant goal-cell or obstacle changes. Steer locally around moving peers. If pair checks dominate, query every grid cell intersecting the interaction radius, deduplicate pairs and compare against a brute-force run on the same seeded positions, including cell boundaries. Require equal contact sets before relying on the faster method.

## Image, motion and frame cost

- **Lamp glows, nearby actors stay flat.** Lock exposure and camera. Compare a matte test surface and the actor with one light toggled. If neither changes, verify light layers, distance, direction and intensity. If only the test surface changes, use a light-responsive actor material, check vertex normals and separate emissive trim from shaded cloth. Move the source to the opposite side. The highlight must follow the source while signs stay legible.
- **Wet surfaces look like mirrors or washed-out paint.** Disable all but direct light. Apply colour conversion once to colour textures and keep masks, roughness and normals as linear data. Test smooth and rough patches side by side. Add reflections back, mask them to wet areas and vary strength by viewing angle. Exclude the reflecting surface and overlays from their own capture. Restore render target, viewport, depth and camera state before drawing the main view. Compare dry and wet patches, then rotate the camera and inspect edges and UI.
- **Sliding feet, repeated hits or synchronized clones.** Sample one actor without camera bob. Compare foot travel during stance with distance covered by the root. Adjust stride phase or pin the planted foot until lift-off. Give each actor independent pose state and share immutable geometry. Trigger an impact once when the action crosses its contact time, including when one slow update skips the exact instant. Pause mid-strike, replay at two render rates and compare contacts, pose and final position.
- **Poor frame times.** Lower only drawing-buffer resolution. If tail times fall, reduce full-screen passes, shadow area or reflection resolution first. If unchanged, freeze the camera and batch repeated static materials in spatial groups, then check draw calls and culling. Hold geometry constant while disabling agent updates in a diagnostic build to isolate CPU cost. For first-use hitches, trace network, decoding, shader compilation and uploads separately. Cache reusable resources, release old ones on restart and rerun a cold start. Restore the target workload and dimensions before claiming a fix.

## Close the loop

Store the failing and passing evidence separately. Record the original symptom, the first divergent tick or frame, one change, the control case and the rollback revision. If the fault persists, undo only that diagnostic change and return to the first divergent event. A repeatable fix becomes a regression test in the game branch. Promote a generally useful diagnostic here without bringing over a device profile or game-specific rule.
