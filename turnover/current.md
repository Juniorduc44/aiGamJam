# Turnover 031
Date: 2027-01-02 UTC · main · previous checkpoint c4220b3.

**[Menus](../experiments/e01-survival-loop/game/README.md#menus)** — Esc opens the [drill selector](../experiments/e02-range/drill-menu.png) or the [extraction map](../experiments/e01-survival-loop/screenshots/area-map.png). Mouse, Tab, arrows and Enter work across menus. The active drill resumes without a reset. NVIDIA X11 at 1280×720 verified menu navigation, remapping, a switch from Crawl to Solo, extraction victory and two valid F8 sessions. The automated sessions do not count toward player progress.

**[Keyboard controls](../experiments/e01-survival-loop/game/README.md#keyboard-controls)** — Esc opens the menu in both modes. The shared layout saves 18 physical key assignments locally. Existing keys remain the defaults. F8 preserves action identifiers and ignores settings input. NVIDIA X11 verified Ctrl crouch, Up Arrow forward after relaunch into extraction, updated prompts and restore. Both isolated F8 exports passed consistency checks. Automated runs use separate settings. Mouse and reserved shortcuts remain fixed.

The range now covers F00–15. Run bash play.sh and press Esc for the guide. [Compact prop](../experiments/compact-prop-plan.md) G00–05 first pass built. The supplied GLB loads privately. Headless checks passed, 850 compact and 825 trainer (each includes 33 menu and keyboard checks), plus 23 extraction, six launcher and 41 tool checks. Earlier NVIDIA runs verified 18 matched circuit routes at 30/60/120 caps, live controls, 115 prop checks, seven audio output windows and both extraction wins.

**[Player checklist](../analysis/player-progress.md).** Root launcher F8 automatically refreshes `logs/playtest-progress.md`. Five player sessions validated, 31 of 91 actions recorded. The [low sweep trial](../experiments/e02-range/foundation.md#f12-follow-up--prone-and-repeated-attacks) passed 64 headless and 67 NVIDIA checks. The marker remains separate from QA approval.

**Next.** Check menu readability and navigation with the player’s preferred layout and display. Review player logs in any order with `python3 _tools/evaluate_logs.py --progress`. Check new action evidence and collect G06 and F15 feedback, including low warning readability and prone camera comfort. Accept older builds where the event evidence is sufficient.

**Open.** Solo and Pair now test a low follow-up after a high miss. Listeners remains the high-only control. The glove and bodies remain proxies. No authored off-hand motion. The hall routing is specific to these fixtures. Desktop listening and player review remain open. Owner accepted partial F01. Owner F02 12/14, direct Z rises open. Local binaries and logs remain private. Human feel, physical audio and competition eligibility pending. OpenGL via the [graphics lab](../setup/graphics.md) works. Vulkan presentation remains blocked on this virtual display. No release or extraction design decision.

[Start](../START_HERE.md) · [Current state](../project/current-state.md) · [Foundation plan](../experiments/foundation-plan.md) · [Playtest evaluation](../analysis/CONTEXT.md) · [Freshness gate](CONTEXT.md)
