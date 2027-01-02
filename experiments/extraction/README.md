# EXTRACTION · London

**Experiment** · Can the choice to turn back with a case while a horde closes in make a player want another run? The owner will judge after playing. Observe whether players can find all three cases without coaching, read an attack, escape around the bus, and choose to redeploy.

## Run the prototype

Use Node 24 and npm in this directory. Run `npm ci`, `npm test`, `npm run build` then `npm exec vite preview`. Serve the resulting dist folder over HTTPS or localhost. The build includes [runtime notices](public/NOTICE.txt).

Deploy with Enter. WASD moves, Shift sprints, mouse or arrows look, left click fires, right click aims, Space fires once. 1, 2 and 3 switch instantly. Use R to reload, E to collect or deliver and F to heal. Carry one case at a time. The green EX marker is behind you at spawn. Escape pauses except during the ten-second intermission.

## Baseline · 2 January 2027

[Original prompt](prompts/01.txt) · [Unedited capture](Extraction_Round_1.jpg) · [Simulation](src/sim.ts) · [Tests](tests/game.mjs)

The original TypeScript prototype uses Three.js meshes, procedural textures, projected lighting effects and synthesized audio. The desktop path uses WebGL 2. A software rasterizer renders the same scene when WebGL 2 is missing. The latter prioritizes compatibility and uses lower resolution. The playfield is a fictional Westminster block. Neither the reference game's code nor its assets are included.

Chrome showed the three markers at spawn (00:00 in the frame) and the pause menu. Its extension logged metadata errors. No game exceptions were observed. Five simulation tests cover deliveries, intermission, pause, swaps, supplies, pathfinding and death. Human playtime, subjective fun and hardware performance are unmeasured. The models are stylized. Compare later passes at spawn with the M4 before moving or firing. Keep creative revisions separate from functional fixes.

## Navigation revision · 2 January 2027

The [frozen Round One source](https://github.com/Juniorduc44/aiGamJam/tree/548cb447e96d7fed0bd302f050771d3e9faf0d4aec45bb799b4602c5e351d1b6/experiments/extraction) produced the screenshot above. The separate navigation revision keeps the visuals intact. The private Site carries the original export under `/round-1/index.html`. The root serves the tested navigation revision.

| Check | Evidence |
|---|---|
| Local contact queries | [Spatial partition](../../research/sources/R010.md) · [implementation](src/neighbors.ts) · [comparison](tests/neighbors.mjs) |
| Pursuit and collision | [Flow field review](../../research/sources/R011.md) · [geometry](src/layout.ts) · [pursuit tests](tests/crowd.mjs) |
| Animation under pause | [Packt sample review](../../research/sources/R012.md) · [glTF test](tests/animations.mjs) |

Run `npm test` before comparing against the baseline. All 12 tests passed here and the production build completed. Vite flagged a chunk over 500 kB. The tests demonstrate functional behavior and candidate counts. Measure frame time separately on hardware. The [next prompt](prompts/02.txt) is recorded for the subsequent combat and telemetry work.
