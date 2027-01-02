# Dead Signal

**Can you get all three signal cells out without firing a shot?**

Dead Signal is a first- and third-person arcade survival prototype built in Godot. You have 150 seconds to pick up three cells and reach the extraction ring alive. A pursuer is closing on the next pickup. Do you spend two rounds to clear the way, dash past, or take the long way around?

[Play on Linux](#play-on-linux) · [Try the range](#firing-range) · [See the route](#one-route-two-finishes) · [Follow development](#follow-development) · [Explore the workspace](#explore-the-workspace)

![Third-person view of a runner with one cell facing an orange pursuer between them and the glowing second cell.](experiments/e01-survival-loop/screenshots/intercept.png)

*E01 · First playable build. The cyan marker is Cell 2. The orange figure is closing the gap. These simple shapes let us test the timing of that decision before we build the characters.*

## Play on Linux

From the root of a clone or extracted playtest ZIP, run the following on Linux x86_64 with **Godot 4.8**.

```bash
bash play.sh               # E02.03 firing range (current build)
bash play.sh --extraction  # E01 extraction
bash preview-glock.sh    # Optional private model preview
```

For updates, run `git pull --ff-only` and then `bash play.sh`. The launcher prints its version. The [preview](preview-glock.sh) looks for a sibling `zombieSurvival` clone containing the experimental model. Otherwise use `bash preview-glock.sh /path/to/zombieSurvival`. The standard range requires no second clone.

For extraction, select **Begin run**. Follow the distance and direction under your health bar. Walk into a cell to recover it and replenish health and ammo. Once you have all three, head for **EXTRACTION**.

**Menus** — Use the mouse or navigate with Tab, arrow keys and Enter. Press Esc in the range to [choose a drill](experiments/e02-range/drill-menu.png). Selecting the active drill resumes your attempt. A different drill starts immediately. In extraction, Esc shows the [area map](experiments/e01-survival-loop/screenshots/area-map.png) with your position, remaining cells and exit.

**[Change keys](experiments/e02-range/keyboard-menu.png)** — Press **Esc → Keyboard controls** in either mode, or choose it on the extraction start screen. Click an action and press a key. Press an occupied key twice to swap assignments. Esc cancels a pending change. Both modes share the saved layout. **Restore defaults** resets all 18 actions.

| Action | Default controls |
| --- | --- |
| Move, sprint, jump, dash | WASD · Shift · Space · Q |
| Aim, fire, reload | Mouse · Left click · R |
| Switch first / third person, pause | V · Esc |

If Godot isn't on your PATH, the [launcher](play.sh) also checks `$HOME/Downloads/games/Godot_Engine` for the matching executable or ZIP. Run `bash play.sh --diagnose` to see what it finds. [More launch options](experiments/e01-survival-loop/game/README.md)

## Firing range

[Player progress](analysis/player-progress.md) updates in `logs/playtest-progress.md` after F8. Play in any order and keep your ZIPs.

[Compact prop plan](experiments/compact-prop-plan.md) · [Foundation field sheet](experiments/e02-range/foundation.md) · 6 course · 7 bench · 8 solo · 9 pair · 0 circuit · Esc guide · H regions · C crouch · Z prone · T reset. Use F8 to save.

**5 · Crawl** — [Try the 14 prone checks](experiments/e02-range/crawl.md). T keeps progress.

![Third-person crawl test](experiments/e02-range/crawl.png)

**4 · Clearance** — [Follow the crouch checklist](experiments/e02-range/clearance.md). Save F8 at 19/19.

![Low and high gates in the clearance lane](experiments/e02-range/clearance.png)

Six mannequins now occupy a seven-lane indoor hall. **F8** saves a private ZIP in `logs/` beside play.sh. **F9** opens the folder. [Audio, local assets and reporting](experiments/e02-range/CONTEXT.md)

**E02 · What happens when you miss?** Press **3**, wait for both infected to settle, then fire into the wall. You spent a round, missed both targets and still changed what both enemies do. Break sight behind a divider and watch where they search.

![Two orange infected approach the firing line after hearing the same shot. Each displays its own state.](experiments/e02-range/listeners.png)

| Key | Try it | Watch for |
| --- | --- | --- |
| 1 | Hit the trainer's chest, then a shin | The exact region and the health lost |
| 2 | Track a crossing target | The hit regions move with the limbs |
| 3 | Fire once or sneak past the two listeners | Each enemy reacts to its own evidence |

**F** swaps pistols, **E** refills reserve ammo outside 7 and 0, and **T** resets targets. The range uses the private compact prop when available and a trainer otherwise. [See the chest-hit screenshot, controls and test results](experiments/e02-range/CONTEXT.md).

## One route, two finishes

We tried the same route twice. Both runs took **Cell 3 → Cell 2 → Cell 1 → extraction**. After Cell 2, one runner kept moving. The other turned to shoot.

![Top-down map of the path around cover, with the encounter near Cell 2. The runner who kept moving finished in 12 seconds and the runner who fired finished in 13.](experiments/e01-survival-loop/screenshots/route.svg)

| Find the first pickup | Make a little room | Reach the ring |
| --- | --- | --- |
| ![Cell 3 is five metres ahead in first person.](experiments/e01-survival-loop/screenshots/first-cell.png) | ![The pursuer flashes on the first hit after Cell 2.](experiments/e01-survival-loop/screenshots/first-person.png) | ![Third-person view of the lit extraction ring three metres away with all three cells.](experiments/e01-survival-loop/screenshots/extraction.png) |
| Cell numbers are landmarks. Choose your own order. | The flash confirms a hit. This pursuer took two shots to drop. | With 3/3 cells, cross the ring to finish. |

<details>
<summary>Compare the two in-game result screens</summary>

| Keep moving · 12s | Turn and fire · 13s |
| --- | --- |
| ![Extraction complete with three cells, no shots and no eliminations.](experiments/e01-survival-loop/screenshots/evade-result.png) | ![Extraction complete with three cells, two shots and one elimination.](experiments/e01-survival-loop/screenshots/combat-result.png) |

</details>

These are scripted runs captured directly in Godot. Both prove you can extract. The one-second difference is just what the clock showed on these runs. [Capture method and playtest notes](experiments/e01-survival-loop/playtest.md)

## Follow development

**E01 · Can you win without fighting?** Yes. A clean getaway counts just as much as a fight. As the crowds grow, can you keep finding a gap, even when gunfire draws more infected?

**E02 · Can you slip away after a loud shot?** The range lets you try it. The original extraction chasers still know your position. Before bringing the new behavior into a larger arena, we want to find out whether you can predict a swing, dodge it and lose pursuit. Extraction is one way to test that idea. The final game mode is open.

- [First build and screenshots](experiments/e01-survival-loop/CONTEXT.md) — what works today and what we still need players to try.
- [Inside zombieSurvival](experiments/zombie-survival-study.md) — follow a shot from trigger pull to hit location, health change and kill credit in our earlier project.
- [30 checks for the next encounter](experiments/extraction-mechanics-qa.md) — follow the troubleshooting flowcharts when a hit, chase or escape feels wrong.

**Try it twice.** On the second run, switch camera views or leave the gun alone. Which moment made you change your route? A cell number, camera view and what you expected to happen help us reproduce it.

## Explore the workspace

[Start here](START_HERE.md) · [Current handoff](turnover/current.md) · [File inventory](INVENTORY.md) · [Tools and workspace graph](_tools/CONTEXT.md)

`main` is the active game jam project. `game-jam-2027` preserves its initial checkpoint. To start your own game, create a fresh branch from `skeleton`. Keep game-specific decisions and assets on your project's branch.

Use `bash play.sh --range-test` for the range, `bash play.sh --test` for extraction and `python3 _tools/workspace_check.py` for workspace links and registries. The workspace builds on [ICM Architect](vendor/icm-architect/README.md). [Upstream provenance and MIT notice](vendor/UPSTREAM.md)
