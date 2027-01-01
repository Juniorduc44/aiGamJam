# How Zombie Survival made each hit count

**Mechanics study · 2027-01-02 · reference only**

Start with the [four-hit trace](#one-life-four-hits-one-defeat) or jump to the [extraction QA sheet](extraction-mechanics-qa.md). [Return to the experiment queue](prior-mechanics-reference.md).

The useful unit of play is a decision about a route. A player can slip past an observer, draw it away, slow one leg, dodge a committed swing or eliminate the threat. Each choice should leave enough evidence to explain what opened the route. The current [Dead Signal experiment](e01-survival-loop/CONTEXT.md) already lets the player extract without a kill quota.

## Which project did we test?

| Source | Evidence gathered | Boundary |
|---|---|---|
| [Range 01 main, b204f03](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/CHANGELOG.md) | Reconstructed the runtime scripts, configuration, scene, tests and two synthetic fixtures from the pinned revision in a separate temporary directory. Executed the [suite](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/run.sh) with Godot 4.8 Standard, isolated home and data folders. **701 passed, 0 failed in 35 invocations**. | The revision still identifies as 0.8.1c. It includes later perception changes marked unreleased. The downloadable 0.8.1c ZIP may differ. Only live, live Hunt and perception suites repeated at 30, 60 and 120 render Hz with 60 Hz physics. |
| [Alder House experimental, bc58f7a](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/README.md) | Read the 0.8.1i gameplay scripts, configs, tests and build notes. Ran an isolated **13-check** probe using its store, attack rules and walker logic with 20 synthetic actors. | No full house scene, imported meshes, physical aiming, sound or desktop performance tested here. The older project's published full-suite numbers are historical. |
| [Dead Signal E01](e01-survival-loop/game/README.md) | Read the player, chaser, arena and tests. Repeated **23 gameplay checks and 5 launcher checks** successfully. | Current prototype only. None of the proposed additions below has been implemented by this study. |

No old assets, game code, saved profiles or player logs were added to this repository. Refer to the [jam constraints](../competition/rules.md) and [asset registry](../competition/asset-registry.md). Use the observed effects as reference for original mechanics. The values below document the source behavior and do not set the balance of the new game.

## One life, four hits, one defeat

A real export from the [Contact test](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/contact.gd) contained this Approach sequence. Every shot used the same pistol instance against the same opponent. These are test events from this review, with fresh synthetic identities.

| Sequence | Contact on the target | HP before | HP removed | HP after | Consequence |
|---|---|---:|---:|---:|---|
| 25 | Left lower leg | 100 | 16.25 | 83.75 | Injury below threshold |
| 26 | Left lower leg | 83.75 | 16.25 | 67.50 | Slow activates once |
| 27 | Left lower leg | 67.50 | 16.25 | 51.25 | Slow stays at the same strength |
| 28 | Head | 51.25 | 51.25 | 0 | Lethal. Damage stops at remaining HP |
| 30 | Defeat record | — | 0 | 0 | References attack 28 and its attacker |

A repeat press during cooldown was rejected. A subsequent practice shot spent ammunition and awarded no additional damage. The next life had a different opponent ID. The pistol retained its own history. **That is the regression to preserve.**

### Trace a disputed hit

```mermaid
flowchart TD
 A[Player presses fire] --> B{Did the recorder see the input?}
 B -- No --> C[Check focus, key mapping and input capture]
 B -- Yes --> D{Was an attack executed?}
 D -- No --> E[Inspect draw, reload, empty and cooldown reasons]
 D -- Yes --> F{Did cover intercept the shot?}
 F -- Yes --> G[Record blocked shot and ammunition spent]
 F -- No --> H{Did the shot reach an active region?}
 H -- No --> I[Record miss and inspect the pose and aim line]
 H -- Yes --> J[Resolve weapon instance, victim life and body side]
 J --> K{Does HP lost equal credited damage?}
 K -- No --> L[Compare raw power, multiplier and remaining HP]
 K -- Yes --> M{Did this hit cross zero?}
 M -- No --> N[Check injury and mobility on that actor]
 M -- Yes --> O{Exactly one defeat linked to this attack?}
 O -- No --> P[Inspect duplicate events, stale life and attack lookup]
 O -- Yes --> Q[Verify the journal and end-of-run totals]
 C --> R[Correct the fault and repeat the same case]
 L --> R
 P --> R
 R --> A
```

This is a diagnostic procedure for the new game. Earlier input coverage varied by subsystem. In particular, a missing record alone cannot prove that the player never pressed the button.

## Identity and damage records

| Question | What the earlier project records | Where to inspect |
|---|---|---|
| Which model? | A stable SHA-256 model key derived from the canonical model definition. The catalog includes 13 models and 23 physical items. | [Identity](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/identity.gd#L3-L21) · [catalog](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/catalog.gd#L23-L43) |
| Which copy? | The model and a unique random seed produce a separate SHA-256 instance key. Two pistols can share the model while retaining separate ammo, owner history, location and usage. | [Identity tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/identity.gd) · [store](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/store.gd#L125-L183) |
| Who was affected? | Player, bag and slots have UUIDs. Depot drills track encounter, life and opponent UUIDs. A depot contact label can be a type such as infected. The attack's victim and encounter resolve the individual. Each land walker has its own UUID and context. | [Drill start](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/drill.gd#L122-L158) · [horde spawn](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/horde.gd#L74-L114) |
| Which action? | Session-scoped request IDs trace intent, decision and outcome. A committed event stores its own key, sequence, actor, item, model and context. A held input may cause multiple actions. | [Recorder](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/core/recorder.gd#L208-L245) · [use](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L989-L1025) |
| Why did it count? | The attack captures source, victim, weapon, region, range, stance, view and health change. A defeat points back to its final attack and source. The counter should be derivable from those outcomes. | [Shot resolution](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/drill.gd#L340-L365) · [injury](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/infected.gd#L191-L207) · [walker outcome](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/horde.gd#L185-L225) |

**Report cross-check.** Across 37 auto-exit ZIPs created by the main suite, every interaction summary reconciled and none had pending requests. Some runs create multiple sessions. Deduplicating by event ID, 46 attacks with before/after HP matched effective damage, and 17 single-contact use records with HP data also matched the recorded contact damage. Six defeats and two player deaths linked to the expected lethal attack, source, victim and life. These checks cover the generated samples only.

### Two pitfalls found in the multi-enemy path

1. **Two damage numbers for one hit.** At the house, the [contact writer](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/core/training.gd#L65-L103) uses base power in the contact row while the event total uses effective damage. A synthetic leg hit yielded 25 on the contact row and 16.25 removed from HP. A finishing hit yielded 25 on the row and 51.25 removed. Summing the four base values happens to give 100, hiding the discrepancy. Compare each individual contact. Keep raw and applied damage explicitly labeled.
2. **Attack and event keys can differ.** The [depot](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L1085-L1094) normally reuses the attack ID for the event. The [house](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L1095-L1118) can issue a different event key around a [nested attack](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L1179-L1187). The probe resolved the defeat through the nested attack ID. A direct lookup by event key missed it. Store explicit links and test both directions. Separately test incoming deaths because the [walker summary](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/horde.gd#L185-L197) only adds final-attack fields for defeat.

**How to reproduce the isolated comparison.** Use a disposable house-scoped profile and twenty distinct walker records. Equip a specific pistol. Inject contacts on one actor's left lower leg, right lower leg, left foot and head. For each, prepare damage, commit a use, resolve it and compare contact, attack and HP. After the second contact neither side should be impaired. The third crosses the threshold on the left. The fourth ends that life. Repeat the end call. We observed 19 other live IDs, the adjacent actor still at full health, one slow, one defeat, 100 credited damage and a passing store audit. This tests bookkeeping and injury logic only. It bypasses the camera, rendering, spawn placement and actual hit detection.

## Functional body and combat

- **19 independently queryable regions.** Head, neck, upper torso, abdomen and pelvis, plus left and right shoulder, upper arm, forearm, hand, thigh, lower leg and foot. Left and right belong to the actor. The range has six segmented trainers. The moving rigs update each region using joint transforms. Hidden first-person geometry remains hittable. A movement capsule handles navigation separately. [Anatomy](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/anatomy.gd) · [body queries](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/body.gd) · [rig tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/rig.gd)
- **Damage and impairment.** Direct damage depends on region. In the previous infected rules, 25 effective points accumulated on either individual leg, including its foot, brought movement down to 65% on a nonlethal crossing and shortened its stride. Both sides were tracked separately. Arms and hands registered hits, but the reviewed rules did not give all 19 regions independent health, severing or named disabilities. Incoming attacks recorded the player's region with a shared damage scale. [Rules](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/contact.gd#L1-L30) · [pose](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/infected.gd#L65-L93)
- **Physical evasion.** An infected warns, swings and recovers. Alternating high and low motions sweep its right hand through space, checking cover and the player's moving regions. A swing can be blocked, evaded or land once. A sidestep can buy time while the same enemy turns to pursue again. [Strike path](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/infected.gd#L94-L189) · [Hunt test](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/hunt.gd)
- **Weapons.** Pistol, rifle with selectable automatic fire, shotgun, reach-limited knife and a training throw. Hip and aimed dispersion, draw delay, cooldown, recoil recovery, preview arc, low-ammo cues and bounded effects exist. The ordinary shotgun path uses a single ray. Area contacts and direct hits have distinct scoring paths. The depot checks exposed regions, obstruction, distance falloff and a single capped damage award for a blast. [Handling](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/handling.gd) · [attack path](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L1027-L1094) · [blast tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/perception.gd)
- **Avigora.** The earlier [model path](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/avigora.glb) is referenced by the [view assembly](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/sidearm.gd) and [import metadata](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/avigora.glb.import). The nightstand checks a specific item. First person adds a gloved grip and aligned sights. A committed shot moves the trigger and slide, ejects a casing and gives recoil feedback. The empty slide stays open. The animated magazine can be interrupted, then reloaded. The previous project documents no separate chamber simulation or second reload hand. [Sidearm tests](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/tests/sidearm.gd) · [limits](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/docs/builds/v0.8.1i.md). Model provenance and eligibility remain open. The binary was not inspected or imported.

## What an infected actually knows

The important distinction is between seeing someone, remembering a place and being close enough to attempt a swing. Each observer owns its own memory.

```mermaid
flowchart TD
 A[Quiet observer] --> B{Visible region, audible cue or shadow?}
 B -- None --> A
 B -- Shadow only --> C[Investigate projected spot]
 B -- Soft sound --> D[Investigate sound location]
 B -- Exposed body --> E[Build alert from sight]
 B -- Loud sound --> F[Alert at the sound location]
 C --> G{New evidence?}
 D --> G
 E --> H{Alert threshold reached?}
 H -- No --> G
 H -- Yes --> I[Chase last visible position]
 F --> J{Visible target in reach?}
 I --> J
 J -- Yes --> K[Windup, hand sweep and recovery]
 J -- No --> L[Follow remembered position around obstacles]
 K --> M{Opponent and player still active?}
 M -- Yes --> J
 M -- No --> N[Record terminal result once]
 L --> G
 G -- Yes --> B
 G -- No --> O{Contact broken long enough?}
 O -- No --> L
 O -- Yes --> P[Search last location, then return to quiet]
 P --> A
```

- **Initial sight.** The earlier observer checks horizontal distance and a forward cone, with a close-range exception to the cone. It probes centers then corners of the player's 19 moving regions. A peeking shoulder can expose a player whose head is hidden. First acquisition ranges were 18 m standing, 13 m crouched, 10.4 m prone in daylight and 8 m prone in darkness or lying still in full shade. Sight builds awareness more slowly in low stances. [Sight logic](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/awareness.gd#L64-L125) · [visibility tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/watch.gd)
- **Retention.** After acquisition, backing away in the open may leave contact intact. Nearby cover can preserve alertness while hiding the player's current location and preventing a new swing. Full concealment outside the stance range breaks visual contact. New audible cues can still update memory. Search expires if nothing is reacquired. This gives the player a reason to turn a corner and change course.
- **Sound and light.** The earlier hearing radii were 7 m walking, 14 m sprinting, 3.2 m crouching and 1.4 m crawling. A barrier reduced the radius to 68%. Weapon cues have separate ranges. In the depot, gunfire points to the shooter and a thrown blast points to its endpoint. A visible cast shadow provokes suspicion at the projected point without confirming the player's position. Test thrown cues separately in a multi-enemy scene. [Hearing](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/awareness.gd#L40-L62) · [shadow and transitions](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/awareness.gd#L127-L202) · [perception tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/perception.gd)
- **Navigation.** A grid path accounts for body clearance, prevents diagonal corner cutting and retries after stalls. The actor physically collides while moving. Pursuit uses the remembered position and records chase duration and travel. [Navigation](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/yard_path.gd) · [routing tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/pursuit.gd)
- **Crowds.** The experimental land supports up to 20 independently sensing walkers. They share routing data and player HP, use placement checks, retire after collapse and can be replaced. The three visual variants share a five-pivot animation scheme with near and far meshes. Model detail and logical regions have separate responsibilities. [Horde](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/alder/horde.gd) · [land tests](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/tests/sidearm.gd#L136-L235)

## Other systems worth retaining

| System | Observed behavior and limitations | Evidence |
|---|---|---|
| Movement | Eight actor-relative headings, slower backward sprint, crouch, prone clearance, crawling, jumps, steps and crawl strokes. Measures displacement after collision, separates air travel and tracks fractions. | [Drive](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L542-L580) · [directions](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/directions.gd) · [movement tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/movement.gd) |
| Camera and aim | First person and shoulder view use normal mode A. B is independent orbit with actor-relative actions. Aim pivots, obstruction, reticle placement and camera collision matter. A/B is distinct from first/third person. | [Camera](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/range.gd#L623-L683) · [view tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/views.gd) |
| Inventory and supply | Focus and proximity, inspect, equip, cycle same-model copies, transfer, drop, reclaim and return to compatible stations. Ammo boxes share compatible reserves, track partial reload sources and keep resupply separate from pickup. Changing equipment or interrupting reload must preserve round counts. | [Transfers](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/core/store.gd#L180-L327) · [ammo tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/ammo.gd) · [restock tests](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/resupply.gd) |
| Durable history | Validated snapshots, checksum, temporary write then rename, revision forks and damaged-save rejection. Old profiles remain separate. Session records can identify interrupted work. Avoid forcing a full history rewrite on each hit in a much larger crowd. | [Persistence](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/core/store.gd) · [restart](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/restart.gd) · [recovery](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/recovery.gd) |
| Drills and retry | Six stationary trainers and five routes covering crossing, occlusion, approach, contact and Hunt. Countdown, free practice, live combat, collapse, cancellation, interruption and retry produce distinct outcomes. Physical interception can become a fight. | [Drill lifecycle](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/game/drill.gd) · [Hunt](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/hunt.gd) |
| Scoring | Session and lifetime totals, by model and instance, hip versus aimed shots, distances, regional contact, evasion, pursuit, stealth, alerts and escapes. Normal and orbit statistics remain separable. Distance XP was a preview. Kill/assist reward sharing and skill-based modifiers were simulations. | [Statistics](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/stats.gd) · [encounters](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/contact.gd) · [scoring](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/core/scoring.gd) |
| Testing and feedback | Damage labels, regional flashes, contact volumes, sounds, casings, impact marks and throw indicators. J combat, K movement, F4 anatomy, F7 recent interactions, F2 performance, F8 report and automatic exit exports. The report includes traces, timing, profile, movement and drill data. | [Feedback](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/feedback.gd) · [HUD](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/game/hud.gd) · [journal checks](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/journal.gd) |
| Failed actions | State at press, reason, decision, effect ID and final status. Keep attempted inputs separate from successful actions. Coverage differs by action family, particularly navigation and camera inputs. | [Diagnostic standard](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/docs/interaction-diagnostics.md) · [recorder](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/core/recorder.gd) |
| Scene boundaries | Range, depot and experimental house separate practice, drills and land encounters. Physical obstacles affect cameras, interactions and pursuit. The house tests check passage, boundaries, cover and site changes. | [Depot](https://github.com/Juniorduc44/zombieSurvival/blob/b204f03ab2d4cd03eb7e6d882a00171ec4588be1/tests/depot.gd) · [house and land](https://github.com/Juniorduc44/zombieSurvival/blob/bc58f7a544332142bdb88edf803b9b1bdd5d600c/tests/alder.gd) |

## Compare with the current build

- [E01 player](e01-survival-loop/game/scripts/player.gd) already supports perspective changes, sprint, jump, dash, reload and a second aim check from the actor to stop shots through cover. Held fire repeats. A shot applies uniform damage to a single enemy collider. There is no persistent weapon instance or shot-by-shot journal.
- [E01 chaser](e01-survival-loop/game/scripts/chaser.gd) has visible body pieces sharing one movement capsule. It always receives the current player position, steers with a local probe and applies damage on a proximity timer. There is no visible swing to dodge and no knowledge to lose.
- [E01 arena](e01-survival-loop/game/scripts/arena.gd) already has a route objective, three single-use cells, increasing pressure, extraction, defeat, timeout and restart. Reticle feedback currently follows firing, including misses. The result counts shots and kills. It cannot yet explain which attack changed the outcome.

**Recommended next playtest.** Keep the objective. Give two infected different sightlines at one cell. Let a quiet detour, an injury that opens a gap and a baited swing all succeed. Make the exit accessible without requiring kills. Judge whether the player can explain what they did and deliberately repeat it. See the [QA sheet](extraction-mechanics-qa.md) for the first tests and remaining work.
