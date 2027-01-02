# EXTRACTION · London

[Play the public game](https://extraction-london.goofypond65536.chatgpt.site/) · [Round One screenshot](Extraction_Round_1.jpg) · [Westminster preview](Extraction_Westminster_03.jpg) · [Comparison and build evidence](iteration-02.md)

Recover three cases and return them to the green **EX** marker behind your starting position. One death ends the run. Do you take a second case to shorten the trip, or keep a hand free to fight on the way back?

## Release status · 2 January 2027

The public game is **v4**, source `364fbfa58c57efbaa3b528dcc6a6d56de6abe0f6`. See [release evidence](iteration-02.md) for the checks and remaining limits.

## Playing the current build

| Action | Controls |
|---|---|
| Deploy and move | Enter to start, WASD to move, Shift to sprint. |
| Look and attack | Mouse or arrow keys to look. Left click to attack, Space for one attack, right click to aim. |
| Change weapons | 1 for M4, 2 for Glock, 3 for knife. R reloads a firearm. |
| Pick up or deliver | E collects a case, ammunition or a medkit. At EX, E delivers every case in hand. |
| Carry two | The second case stows your weapon. Press G to drop the second case and draw the previous weapon. Return to the dropped case to collect it again. |
| Heal | F uses a medkit when injured. |
| Settings and pause | Esc opens settings before deployment or pauses a live run. Adjust volume, mouse sensitivity and Crosshair Studio, review bindings or open the leaderboard. Esc returns one screen at a time. |

The wave tally counts kills. Securing the third case advances the wave even when enemies survive. The next horde waits through a **three-second countdown** with pause disabled. The [original prompt](prompts/01.txt) and frozen Round One version retain the initial ten seconds. See [carry tests](tests/carry.mjs) and [wave progression](tests/progression.mjs).

### Medkits and combat XP

The player starts each run with two kits and five slots. A normal hit earns 10 XP, a critical hit earns 25 XP, and a kill adds 50 XP. At **1,000**, **2,500** and **4,500** cumulative XP you gain one empty slot each. Each additional slot costs 500 XP more than the previous one. Collect kits with E to fill the space. Unused kits, earned XP and capacity carry over between waves and reset on a new run. [Simulation](src/sim.ts) · [XP awards](src/stats.ts) · [Threshold tests](tests/med-xp.mjs)

### Arcade scores

Open **Leaderboard** from the title, pause menu or game-over screen. Select a name to inspect the full run. Back restores your place in the list. Only the best run per passkey-protected name ranks. Rankings use waves lasted, then kills, then shortest time. The [name entry form](src/arcade.ts) supports keyboard composition. The [stats view](src/board.ts) includes weapon use, accuracy, XP, time and a shortened score hash.

- **Local** keeps up to 250 runs in this browser. **Session** means browser storage failed and the result is only in memory.
- **Global** shares the arcade name and run details publicly. The score service asks you to register a passkey for a new name or use its existing passkey. You can choose Local instead. If confirmation is canceled, retry or select Local. The badge shows where the result was saved.
- The [score service](server/handler.mjs) validates submissions and uses [passkey checks](server/passkeys.mjs) for name ownership. A score hash checks consistency. Neither the hash nor name ownership proves fair play. The [optional GitHub mirror](../../workers/README.md) can leave public results in Git history. Keep any token on the server.

## Run locally

Use Node 24 and npm in this directory. Open the localhost address printed by Vite.

```sh
npm ci
npm test
npm run build
npm exec vite preview
```

The static export in `dist` supports local saves on localhost or HTTPS. Its [bundled feed](public/data/leaderboard.json) is a snapshot. For a server build, run `node server/build.mjs` after the static build and follow the [service setup](../../workers/README.md). Check the deployment origin and database binding before testing global writes. [Score tests](tests/scores.mjs) and [passkey fixtures](tests/passkey.mjs) cover the service contract. The optional virtual authenticator tests require Playwright and Chromium. Physical passkey use remains unverified.

## Baseline and evidence

The [frozen Round One source](https://github.com/Juniorduc44/aiGamJam/tree/548cb447e96d7fed0bd302f050771d3e9faf0d4aec45bb799b4602c5e351d1b6/experiments/extraction) preserves the first playable build. Use a separate checkout for comparison. Its five simulation checks covered deliveries, countdown, pause, supplies, combat and death. The later navigation checkpoint passed 12 tests. Those historical results apply to their own revisions.

| Check | Implementation and evidence |
|---|---|
| Nearby contacts | [Spatial grid](src/neighbors.ts) · [Exhaustive comparison](tests/neighbors.mjs) · [Research notes](../../research/sources/R010.md) |
| Pursuit around the bus and railings | [Geometry](src/layout.ts) · [Chase tests](tests/crowd.mjs) · [Research notes](../../research/sources/R011.md) |
| Animation and atmosphere | [Animation fixture](tests/animations.mjs) · [Rig](tests/rig.mjs) · [Lighting](tests/night.mjs) · [Audio](tests/audio.mjs) · [Reader applications](../../research/sources/R013.md) |
| Feedback and controls | [Second prompt](prompts/02.txt) · [Telemetry](tests/stats.mjs) · [Crosshair Studio](tests/studio.mjs) · [Settings](tests/preferences.mjs) |

The owner will judge whether players find the objectives, read an incoming attack, escape around the bus and want to redeploy. A software-rendered screenshot cannot establish [hardware frame pacing](../../setup/browser-quality.md) or listening quality.
