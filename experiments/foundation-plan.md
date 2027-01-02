# Foundation plan · character, environment and infected

[Start here](../START_HERE.md) · [Iteration procedure](foundation-testing.md) · [E02 range](e02-range/CONTEXT.md) · [Mechanics questions X01–X30](extraction-mechanics-qa.md)

**Purpose.** Use the range as a repeatable place to prove that movement, equipment, surroundings and infected behave consistently. A player should be able to predict what will happen, explain what happened and repeat it deliberately. Keep the setting, story, win conditions and final balance open.

**Resume here.** [Awareness and navigation trials](awareness-navigation.md) extend F10–15. [Field sheet and results](e02-range/foundation.md). F03–15 built. See the [compact prop plan](compact-prop-plan.md) and collect [player actions in any order](../analysis/player-progress.md). Keep F00–02 as controls. Owner accepted partial F01. Direct Z rises remain open for owner review.

## Choose the next playable change

```mermaid
flowchart TD
 A[Read current state and last result] --> B[F00 Establish a baseline]
 B --> C[F01 to F04 Character and clearance]
 C --> D[F05 to F06 Cameras and anatomy]
 D --> E[F07 to F09 Assets and interactions]
 D --> F[F10 to F12 One infected]
 E --> G[F13 Combat interruption and reset]
 F --> G
 G --> H[F14 Two independent observers]
 H --> I[F15 Repeatability and player review]
 I --> J{Evidence covers the planned cases?}
 J -- No --> K[Reopen first missing or failed case]
 K --> A
 J -- Yes --> L[Review what to keep before choosing a game loop]
```

The arrows show the normal order. Use the prerequisites below to run independent rows early. A missing art asset can block its visual comparison while proxy tests continue. Each row is a proposed experiment. Split its numbered steps into smaller playable changes if a failure would have multiple explanations. Run the [diagnostic loop](foundation-testing.md) after each change.

| ID | Independently demonstrable outcome | Needs | Related cases | Status |
|---|---|---|---|---|
| F00 | Reconstruct a baseline input and result | E02 | X03, X04, X27 | [PASS for F00](../setup/graphics.md#f00-input-and-replay-evidence) |
| F01 | Stand and crouch in a clearance lane | F00 | X17, X26 | [19/19 replay, owner trial partial](e02-range/clearance.md) |
| F02 | Go prone, crawl and rise safely | F01 | X17, X26 | [14 of 14 replay, owner 12 of 14](e02-range/crawl.md) |
| F03 | Combine movement, transitions and interruptions | F02 | X26 | [Eight directions and interruptions · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F04 | Traverse a measured obstacle course | F03 | X19, X26 | [Paired course and landings · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F05 | Aim and change view against cover | F02 | X06, X25 | [Cover and camera · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F06 | Verify pose and region hits on both bodies | F03, F05 | X05, X07, X17 | [19 regions per rig · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F07 | Fit and operate a weapon in both views | F05, F06 | X02, X20 | [Two visuals and six poses · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F08 | Exercise weapon decisions and ammunition | F07 | X03, X04, X06, X21 | [Magazine and cancellation · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F09 | Reach, use and release a test object | F04, F08 | X22 | [Reach and ownership · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F10 | Isolate sight, hearing and memory | F04, F06 | X10, X11, X18 | [Cue and expiry · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F11 | Follow a remembered point around obstacles | F10 | X13, X19 | [Gate and impaired movement · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F12 | Receive, evade and block one strike | F06, F11 | X12, X13 | [High and low evasion · REVIEW](e02-range/foundation.md#f12-follow-up--prone-and-repeated-attacks) |
| F13 | Interrupt an attack, retire and reset | F08, F12 | X01, X07–X09, X15 | [Injury and fresh lives · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F14 | Keep two infected independent | F13 | X01, X10–X13 | [Two actors and strikes · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |
| F15 | Repeat a combined course across views and timing | F09, F14 | X16, X27, X29 | [18 matched graphical routes · REVIEW](e02-range/foundation.md#final-automated-review--2027-01-02) |

## Character and environment

**F00 · Establish the control.** 1. Record build and local changes, run both existing suites and launch a fresh Anatomy drill. 2. Fire once at a fresh chest, press again during cooldown, then fire at the wall after recovery. 3. Export and reconstruct the three decisions. Pass when the first hit accounts for its HP change, the rejection spends nothing and the miss spends one round. Record any missing links before extending the event format. Keep the starting layout and a repeatable input sequence.

**F01 · First playable change.** Add a standing marker, a marked low opening and an open exit. Choose the opening above measured crouched height and below standing height. Record the dimensions. See the [first iteration card](foundation-testing.md#first-iteration-card--f01) for the exact sequence and release conditions.

**F02 · Prone.** 1. Add a lower passage admitting only the prone body. Enter from crouch and from standing in open space. 2. Crawl forward, backward and sideways, turn beside a wall, then try both taller poses under the roof. 3. Leave and rise. Pass when the full prone footprint including legs stays outside solids, blocked transitions preserve pose and eye height, and all supported transitions recover in open space. Verify a reset mid-crawl. Check visible feet and hands separately from collision.

**F03 · Movement.** 1. Mark equal-duration paths in eight directions for each pose. Compare diagonal and axial speed, start, brake, reverse and turn. 2. Try sprint, jump and dash at rest, in motion, under cover, in air and during a stance transition. Define the intended allow, reject or transition rule before each new combination. 3. Pause, release input, resume and reset during motion. Pass when movement matches the declared speed and direction, no rejected action spends a cooldown, no extra airborne jump occurs and no input stays latched. Log actual grounded displacement for footsteps.

**F04 · Obstacle course.** 1. Pair a passable doorway, step and slope with one too narrow, high or steep. Mark the intended limits before testing. 2. Approach head-on, diagonally and backward. Slide along walls, turn in a corner, descend a ledge, land and dash into a barrier. 3. Repeat at each valid height. Pass when legal routes work without sticking, invalid routes stop without penetration, landing restores grounded actions once and pushing against a wall produces no travel credit or repeating footstep cues.

**F05 · Camera and cover.** 1. Switch first and third person while standing, crouching and prone, including beside a wall and under a roof. Zoom where supported. 2. Aim at a visible mark with the weapon path blocked by a crate. Fire, step clear and repeat. Pass when view changes preserve position, heading, pose and ammunition, the camera stays clear of solids, and only the unobstructed shot damages the target. Both fired shots spend a round. Check recorded view against the screen.

**F06 · Anatomy.** 1. Display the planned region overlay independently of character visibility. Probe all 19 named regions on both rigs in supported poses with side-specific markers. 2. Repeat during turning, crossing, jumping and crawling. Shoot a known gap and an occluded limb. 3. Compare fresh and depleted trainers. Pass when transforms follow the visible pose, anatomical left and right remain correct in both views, gaps miss, cover blocks and each contact reconciles HP before and after. A depleted trainer may record contact without damage or kill credit.

## Assets and interaction

**F07 · Reference asset.** 1. Inspect the proxy and [private Glock](../competition/asset-registry.md) at identical scale markers and camera poses. Inspect materials, grip, forward axis, sights and muzzle. 2. Fire, empty, reload and swap. Compare slide, recoil and hand placement in both views and each stance. 3. Repeat with the model absent. Pass when supported visual actions match a committed event once, the model does not obscure intended aim or separate from the hand and the fallback preserves shot outcomes. Record missing animation support explicitly. Reuse this comparison for each new character or item, including joints and collision boundaries.

**F08 · Weapon state.** 1. Label two identical copies. Fire one, hold the trigger, tap during cooldown and fire empty. 2. Partially reload, interrupt before transfer, swap and retry. Compare full magazine and empty reserve. 3. Repeat a cover hit and true miss. Pass when each accepted semiautomatic press fires once, each rejection explains itself without a shot, the other copy is unchanged and ammunition balances across both magazines, reserve, fired rounds and explicit resupply. Separate dry feedback from shot noise.

**F09 · Object interaction.** 1. Place one inert pickup just inside reach, then outside reach and behind a wall. 2. Focus, take, try a duplicate take, drop and recover it at a doorway. 3. Repeat with an ammo-bearing item and reset during use. Pass when focus matches the reachable object, blocked use explains why, a single instance changes owner once per accepted action and neither ammo nor copies multiply. Keep this a small fixture independent of inventory design.

## Infected and combined behavior

**F10 · Perception.** 1. Use one quiet infected and reset memory between trials. Compare silent exposure, silent full cover, sound behind cover and neither cue. 2. Repeat at marked near and far points for all poses, including one exposed limb. 3. Break sight, move silently, wait for search expiry, then make a new sound. Pass when each response identifies its actual cue, location and observer, unseen motion does not update memory, and the actor can return to quiet and reacquire. Declare detection boundaries before testing. Do not infer damage from hearing.

**F11 · Pursuit.** 1. Follow a visible player down a clear lane, then around a corner and through a passable doorway. 2. Close the route, reopen it and repeat with an impaired leg. 3. Lose contact behind cover. Pass when the recorded goal matches known information, the actor makes progress on reachable paths, handles an unreachable goal within a declared retry budget, recovers when reopened and searches the remembered location. Compare goal, planned path if available and actual motion separately.

**F12 · Incoming strike.** 1. From the same mark, allow a complete windup and stand still. 2. Repeat with a timed sidestep, a solid barrier and an out-of-reach position. 3. Compare a high swing against crouching and prone regions. Wait through recovery and approach again. Pass when one intersecting swing applies one wound to the correct region, a missed or obstructed sweep deals zero and the next attack begins only after recovery. Verify a readable warning in both views. Flag persistent immunity from a fixed swing height for design review.

**F13 · Injury, death and reset.** 1. Isolate left and right leg damage above and below the slowdown threshold. Compare an unaffected actor. 2. Compare a surviving hit with a lethal hit during windup, swing and recovery. Replay the lethal event. 3. Reset during each phase and after player death. Pass when impairment stays with the correct life without stacking unexpectedly, each lethal event earns one kill, no later contact comes from a retired actor, and new lives start without old wounds or queued actions. Check visible reaction or fall, interruption and timing independently of HP. Preserve intended spent ammunition across drill resets.

**F14 · Two observers.** 1. Put one infected in sight and one behind cover. Make one cue audible to only one, then one audible to both. 2. Cross their paths at a doorway, injure one, evade the other, retire one and reuse its spawn. Pass when cues, memory, paths, HP, cooldowns and credit remain attributable to distinct lives, neither passes through solid geometry and simultaneous strikes each reconcile to a separate valid contact.

**F15 · Combined review.** 1. Chain low passage, object use, camera switch, cover shot, pursuit, evasion and reset. Repeat without firing. 2. Re-run at 30, 60 and 120 render Hz where achievable with fixed physics and matched inputs. Record achieved conditions, first load separately, then repeat the same route three times per variant. 3. Ask the player to predict the next response and repeat an intentional escape. Pass when discrete outcomes agree under matched conditions, motion stays within predeclared tolerances, the player can explain the cues and no reset leaks state. Report unavailable rates as NOT_TESTED. Inspect frame times separately from mechanics. No FPS target is adopted here.

## Boundary of this plan

Related X IDs are traceability pointers. Only close a question when its full scenario has evidence. Keep extraction objectives X14–X16, automatic and thrown actions X23–X24, independent orbit X25, persistent records X27–X28 and crowds X30 in the [later queue](extraction-mechanics-qa.md) where they exceed these drills. Decide on further game design with the owner after reviewing demonstrated strengths, remaining failures and human feedback. No change to the shared QA baseline.
