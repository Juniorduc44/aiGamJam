# Westminster playtest · 2 January 2027

[Play version 4](https://extraction-london.goofypond65536.chatgpt.site/) · [Controls](README.md) · [Browser verification](../../quality/browser-games.md)

| Original | Westminster preview |
|---|---|
| ![Original view of the street](Extraction_Round_1.jpg) | ![Revised street and optic](Extraction_Westminster_03.jpg) |

Both captures use the starting view and software rendering. Compare sight clearance, bus and shop windows, hostile silhouettes and case markers. The second capture predates the XP capacity display. Neither image measures motion or hardware performance.

## What changed in play

- Pick up the first case and keep fighting. A second case stows the weapon. G drops the second case within reach. E at EX banks both. Three cases end the wave, even when infected remain.
- The wave counter resets when the new horde spawns. The run counter persists. The wave starts with ten infected and adds three per wave up to 64. The [seeded test](tests/progression.mjs) covers waves 1 through 26.
- Each new medkit slot starts empty. Existing supplies, slots and combat XP carry between waves. Death resets them. [Threshold tests](tests/med-xp.mjs) check rollover and manual pickup.
- Guest play remains open. Save global claims a name on the first confirmed passkey registration. Subsequent writes require the corresponding passkey. There is no lost-key reset or real-world identity badge. Ranking retains one best score per normalized name, ordered by wave, kills and shortest time. Local history cannot displace ranked players.
- A zero-length simulation step used to produce an invalid velocity, which reached the camera and stopped the audio update. The [simulation](src/sim.ts) now skips invalid steps while the render loop continues. [Start and resume regression](tests/game.mjs).

## Release evidence

Public Site v4 uses source `364fbfa58c57efbaa3b528dcc6a6d56de6abe0f6`. The hosted game, pre-deployment settings, pause menu, wave HUD, XP progress and empty global board opened in Chrome. The live database reported the scores, challenges and players tables. No synthetic player was registered on the live site.

The TypeScript check, Vite build and Worker bundle passed. All 52 game and service tests ran with Node 24, Chromium and virtual authenticators. Seven [validator and relay tests](../../_tools/test_validate_score.mjs) passed separately. The [offline browser test](../../_tools/verification/arcade_passkey.mjs) exercised the built Worker, SQLite migrations, guest deployment, death, virtual passkey registration, one stored score, cleared storage, and the same first-place score and stats from an independent profile. Run it with Playwright installed and PLAYWRIGHT_CHROMIUM_EXECUTABLE_PATH pointing to the local Chromium executable.

A real passkey write on the public origin, device recovery, target GPU timing and subjective audio quality remain unverified. The server rejects inconsistent totals and implausible counters. It does not replay the run. Keep ranking integrity and device ownership as separate checks.
