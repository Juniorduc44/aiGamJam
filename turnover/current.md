# Turnover 035
Date: 2027-01-02 UTC · main · previous checkpoint a7b2fc5.

**[Awareness and navigation](../experiments/awareness-navigation.md)** — The range now uses inflated grid detours, physical hull sweeps and bounded stall recovery. The former 12-second Solo failure reached a valid warning in 179 ticks. NVIDIA verified the gate stall and recovery, 18 matched Circuit trials, controls, sweep, perception, F00–02, mix, prop and both extraction routes. Replay audio teardown fixed and rechecked. Extraction keeps its own steering.

The isolated ramp and 1/4/12 actor lab passed 17 checks five times. Avoidance reduced contacts and increased completion time. [R006](../research/sources/R006.md) and [R007](../research/sources/R007.md) document the references. Four optional plugins passed [private smoke tests](../_tools/verification/navigation-addons.md) with editor limitations. No game plugin dependency. Human feel, real stairs and production crowd scale remain open.

**[Zombie detection](../experiments/e02-range/foundation.md#zombie-detection)** — Shared senses now drive the range and extraction. The owner’s posture, visibility, hearing, suspicion, search and strike rules passed 96 isolated checks headlessly and on NVIDIA. Controls, 67 sweep checks, two F8 reviews and both extraction replays passed. Sun rays approximate projected shadows. Nearby confirmed memory can persist per the supplied rule. Only the pistol has a live weapon emitter. The first Listener and Circuit cover were adjusted to preserve the drills.

**[Menus](../experiments/e01-survival-loop/game/README.md#menus)** — Esc opens the [drill selector](../experiments/e02-range/drill-menu.png) or the [extraction map](../experiments/e01-survival-loop/screenshots/area-map.png). Mouse, Tab, arrows and Enter work across menus. The active drill resumes without a reset. NVIDIA X11 at 1280×720 verified menu navigation, remapping, a switch from Crawl to Solo, extraction victory and two valid F8 sessions. The automated sessions do not count toward player progress.

**[Keyboard controls](../experiments/e01-survival-loop/game/README.md#keyboard-controls)** — Esc opens the menu in both modes. The shared layout saves 18 physical key assignments locally. Existing keys remain the defaults. F8 preserves action identifiers and ignores settings input. NVIDIA X11 verified Ctrl crouch, Up Arrow forward after relaunch into extraction, updated prompts and restore. Both isolated F8 exports passed consistency checks. Automated runs use separate settings. Mouse and reserved shortcuts remain fixed.

The range now covers F00–15. Run bash play.sh and press Esc for the guide. [Compact prop](../experiments/compact-prop-plan.md) G00–05 first pass built. The supplied GLB loads privately. Headless checks passed, 964 compact and 939 trainer (each includes 33 menu and 96 perception checks), plus 24 extraction, six launcher and 43 tool checks. Earlier NVIDIA runs verified 18 matched circuit routes at 30/60/120 caps, live controls, 115 prop checks, seven audio output windows and both extraction wins.

**[Player checklist](../analysis/player-progress.md).** Root launcher F8 automatically refreshes `logs/playtest-progress.md`. Six player sessions validated, 31 of 91 actions recorded. The [low sweep trial](../experiments/e02-range/foundation.md#f12-follow-up--prone-and-repeated-attacks) passed 64 headless and 67 NVIDIA checks. The marker remains separate from QA approval.

**Next.** Review the next Solo and Pair F8 for navigation and posture comparisons. Check shadow suspicion and retained contact before changing memory behavior. Review player logs in any order with `python3 _tools/evaluate_logs.py --progress`. Check new action evidence and collect G06 and F15 feedback, including low warning readability and prone camera comfort. Accept older builds where the event evidence is sufficient.

**Open.** Solo and Pair now test a low follow-up after a high miss. Listeners remains the high-only control. The glove and bodies remain proxies. No authored off-hand motion. The hall routing is specific to these fixtures. Desktop listening and player review remain open. Owner accepted partial F01. Owner F02 12/14, direct Z rises open. Local binaries and logs remain private. Human feel, physical audio and competition eligibility pending. OpenGL via the [graphics lab](../setup/graphics.md) works. Vulkan presentation remains blocked on this virtual display. No release or extraction design decision.

[Start](../START_HERE.md) · [Current state](../project/current-state.md) · [Foundation plan](../experiments/foundation-plan.md) · [Playtest evaluation](../analysis/CONTEXT.md) · [Freshness gate](CONTEXT.md)

**Asset refinement.** [R009](../research/sources/R009.md) integrates R008 into the [asset workflow](../quality/asset-refinement.md). Use the [iteration record](../_templates/asset-iteration.md) on the next asset task. Native Blender baking was smoke-tested. A real prop comparison and runtime acceptance remain pending.

Reusable branch promotion verified at ad08b88 on origin/skeleton.
