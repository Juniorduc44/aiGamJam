# Extraction mechanics · troubleshooting and QA

Working proposal, 2027-01-02. [Source study and measured trace](zombie-survival-study.md) · [Current prototype](e01-survival-loop/CONTEXT.md) · [Experiment queue](prior-mechanics-reference.md)

**Play question** — Can a player read two approaching enemies, deliberately create a short opening and reach a signal cell before it closes? Keep the three-cell extraction win condition. Compare routes with the same initial layout. Record what the player predicted, what happened and whether they chose to retry.

This sheet describes proposed tests for the new game. Every row starts **NOT TESTED** for the proposed behavior. Existing E01 evidence lives in its [playtest record](e01-survival-loop/playtest.md). A source-game pass never promotes a new-game result. [Range results](e02-range/CONTEXT.md) cover selected component tests separately. These checks are scoped to this project and do not change the reusable QA register.

```mermaid
flowchart TD
 A[Start a repeatable two-enemy encounter] --> B{Can I identify each actor and each item?}
 B -- No --> C[Correct ID creation and lifetime]
 C --> A
 B -- Yes --> D{Can I reconstruct a single shot?}
 D -- No --> E[Inspect input, cover, body region and HP]
 E --> A
 D -- Yes --> F{Can the player change the pursuit?}
 F -- No --> G[Inspect cues, injury, search and swing timing]
 G --> A
 F -- Yes --> H{Can I extract by dodging and by fighting?}
 H -- No --> I[Change one route or timing variable]
 I --> A
 H -- Yes --> J{Can a player explain and repeat the choice?}
 J -- No --> K[Improve the cue or feedback and retest]
 K --> A
 J -- Yes --> L[Record evidence and expand the encounter]
```

**Use the sheet** — Test one row on a named build with a repeatable setup. YES requires evidence. On NO, check the indicated subsystem and repeat the same setup after one change. Record BLOCKED with the missing dependency and continue unaffected rows. For owner feedback record the observed choice and the player's explanation. Stop widening the experiment if the encounter cannot be explained.

## First playable test

A short lane leads to one cell, with a longer route behind cover. One observer watches the short lane and another is close enough to hear a loud action. A gap beside the first observer allows a timed dodge. Keep the current cameras and dash available. Use simple art until the choices work.

| ID | Yes/no acceptance question | If no, inspect |
|---|---|---|
| X01 | Do two visually identical enemies have distinct life IDs? Does reusing a spawn point give the replacement a fresh ID with no old wounds? | Spawn, pooling and retirement |
| X02 | Do two copies of the same weapon share a model key while keeping separate instance IDs, magazines and usage? | Catalog versus item state |
| X03 | Can a single press be followed through decision, shot, weapon, target life, body region, applied damage and result? Can a defeat be traced back the other way? | Request, event and attack links |
| X04 | Can an empty or cooldown-rejected input be explained without creating a shot, extra noise, damage or credit? Does an actual miss consume one round? | Trigger state and feedback |
| X05 | Can a shot hit the correct left or right region on a moving target in both views, while a shot passing between the legs misses? | Separate movement shape from hit regions, update poses before queries |
| X06 | When the camera sees past a crate but the actor is blocked, does the shot hit cover, spend one round and leave the target untouched? | Camera and actor aim paths |
| X07 | For every contact, does applied damage equal HP before minus HP after? Do contact, HUD, journal and total agree even if raw power differs? | Region scaling, overkill clamp and report fields |
| X08 | Can damage accumulate separately on each leg, cause a visible slowdown on just one enemy and avoid multiplying that slowdown on repeated hits? | Side mapping, threshold and stride |
| X09 | If the lethal effect is delivered twice, does the correct victim yield exactly one kill, with no second damage, ammo charge or reward? | Effect deduplication and life state |
| X10 | Can the player slip behind cover and change direction without the unseen enemy learning the new position? Can a fresh sound draw only observers in earshot? | Visibility, listener range and memory |
| X11 | Does a shot draw attention to its firing point even after the shooter moves? Does a quieter route change who notices? | Cue position, occlusion and observer independence |
| X12 | Can the player see a windup, sidestep the committed swing and escape during recovery? Does staying put produce exactly one contact while a barrier blocks it? | Hand path, player regions, cover and attack state |
| X13 | Can that same pursuer turn and threaten again after the miss, then stop searching when contact is lost? | Recovery, remembered position, navigation and search expiry |
| X14 | Can the player collect three distinct cells and extract both with zero kills and after fighting, with identical objective credit? | Pickup identity, exit gate and scoring |
| X15 | Do death, timeout, retry and successful extraction each end the old run cleanly, with no delayed strikes or duplicate cell credit in the next one? | Run identity, queued work and reset |
| X16 | Can the owner identify which action opened the lane, repeat the maneuver intentionally and describe a different route worth trying? | Human playtest, cue clarity and timing |

### Evidence to capture

Use a local test trace. Record run, life, input request, attack, weapon model and instance, target, side and region, HP before and after, effective damage, decision reason and final result. Link the kill to the lethal attack explicitly. Track observer ID, stimulus, remembered point, state and strike result for failed escapes. Distinguish a shot flash from a confirmed hit. Collect mapped game actions only and keep raw exports out of Git.

A useful negative control for X07 is one limb hit and one finishing hit with different effective damage. Check them individually. A correct grand total can hide two wrong contact rows.

## Further coverage from the prior project

| ID | Yes/no acceptance question | If no, inspect |
|---|---|---|
| X17 | Are all 19 regions queryable on both characters during turning, jumping, crouching, crawling and first-person hiding? | Joint transforms, side conventions and debug overlay |
| X18 | Can posture, exposed limbs, nearby cover and a cast shadow produce distinguishable reactions without granting a strike through a wall? | Initial detection versus retained contact and shadow-only suspicion |
| X19 | Does the enemy navigate around a corner, retry when obstructed, respect its impaired speed and search the last known location? | Collision clearance and path invalidation |
| X20 | Do the sidearm's sights, trigger, slide, recoil, casing, last-round lock and magazine respond to the same committed state in both views? | Weapon presentation, draw, empty state and reload interruption |
| X21 | Can matching ammo sources fund a partial reload, cancel cleanly and retry without creating rounds or changing another copy? | Source IDs, reserve ownership and transfer time |
| X22 | Can an item be inspected, collected, dropped, recovered and returned without changing its identity or gaining free ammo? Does a wall block interaction? | Focus, reach, ownership and compatible slots |
| X23 | Do single presses, held automatic fire, queued actions, switching, repeated melee and thrown effects resolve distinctly and credit each affected actor at most once per effect? | Per-weapon input rules, reach and contact grouping |
| X24 | Does a thrown distraction lead observers to the landing point while a dry click stays local? | Sound generation and position |
| X25 | Do normal views and independent orbit preserve actor heading, collision, weapon state and accurate view attribution? | Camera mode versus actor controls |
| X26 | Do eight-way travel, backward sprint, wall slides, steps, crawl strokes and airborne motion reconcile with real displacement? | Post-collision movement and fractional carry |
| X27 | Do the recent-input list, body overlay, encounter history, per-item and per-model summaries, session/lifetime views and local export reconcile? Are practice and rejected actions excluded from combat rewards? | Trace completeness, scopes, aggregation and scoring |
| X28 | Do interrupted saves, stale records and missing storage preserve the last good state and report the problem? | Revision handling, validation and publication |
| X29 | Do standstill, crossing, partial cover, approaching, close contact and pursuit cases remain reproducible at 30, 60 and 120 render Hz with fixed physics? | Physics timing, pose synchronization and retry fixtures |
| X30 | Under a crowd load, can each agent hear, pursue, strike and retire independently without sharing wounds, corrupting player health or causing unacceptable frame spikes? | Per-actor state, shared player, sight-query cost, event writes and render timing |

**Design choices still open.** Final enemy count, balance values, persistence between runs, rewards and presentation need evidence. An independent orbit mode and the broader inventory can be tested after the short encounter. The preferred Avigora asset is tracked in the [registry](../competition/asset-registry.md). Its availability does not block testing with original placeholders.
