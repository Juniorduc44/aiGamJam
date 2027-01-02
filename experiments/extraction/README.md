# EXTRACTION · London

**Experiment** · Can the choice to turn back with a case while a horde closes in make a player want another run? The owner will judge after playing. Observe whether players can find all three cases without coaching, read an attack, escape around the bus, and choose to redeploy.

## Run the prototype

Use Node 24 and npm in this directory. Run `npm ci`, `npm test`, `npm run build` then `npm exec vite preview`. Serve the resulting dist folder over HTTPS or localhost. The build includes [runtime notices](public/NOTICE.txt).

Deploy with Enter. WASD moves, Shift sprints, mouse or arrows look, left click fires, right click aims, Space fires once. 1, 2 and 3 switch instantly. Use R to reload, E to collect or deliver and F to heal. Carry one case at a time. The green EX marker is behind you at spawn. Escape pauses except during the ten-second intermission.

## Baseline · 2 January 2027

[Original prompt](prompts/01.txt) · [Unedited capture](Extraction_Round_1.jpg) · [Simulation](src/sim.ts) · [Tests](tests/game.mjs)

The original TypeScript prototype uses Three.js meshes, procedural textures, projected lighting effects and synthesized audio. The desktop path uses WebGL 2. A software rasterizer renders the same scene when WebGL 2 is missing. The latter prioritizes compatibility and uses lower resolution. The playfield is a fictional Westminster block. Neither the reference game's code nor its assets are included.

Chrome showed the three markers at spawn (00:00 in the frame) and the pause menu. Its extension logged metadata errors. No game exceptions were observed. Five simulation tests cover deliveries, intermission, pause, swaps, supplies, pathfinding and death. Human playtime, subjective fun and hardware performance are unmeasured. The models are stylized. Compare later passes at spawn with the M4 before moving or firing. Keep creative revisions separate from functional fixes.
