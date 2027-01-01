# E01 validation and feedback
Date: 2027-01-02 (Asia/Manila). Implementation original, no old game source/art copied. Temporary visual meshes constructed in Godot. No external audio/music.
Engine: Godot 4.8.stable.official.6b1d9928d.
- Editor headless import and launch: PASS, no reported project errors.
- Initial regression: 18/20 PASS; two hit detection failures caused by ray ending at target surface. Extended second ray slightly along the aim direction, re-tested.
- Final headless regression: 23 PASS / 0 FAIL. Real movement, jump, pursuit, camera switching, shot and ammunition state, covered and shoulder-view hitscan, enemy elimination, reload, proximity/duplicate pickup, extraction, defeat, timeout and restart tested.
- Windows release export: BLOCKED, missing matching export templates; no build produced.
- Human play and fun remain untested. See scripted captures below. Threat steering uses local obstacle probes, not robust navmesh. No audio, animations, multiplayer or final assets. User playtest required.
## Playtest questions
1. Which perspective feels comfortable?
2. Is the shooting feedback readable and satisfying?
3. Is the enemy pressure too low, fair, or overwhelming?
4. Is finding/recovering the three cells and extracting enjoyable or tedious?
5. Did you want to replay, and why?
6. Any clipping, input, UI, collision or performance defects?
Result: iterate after owner feedback. Do not declare fun PASS or promote the prototype into production without user acceptance.

## Portable launcher validation
- Five isolated Python launcher tests passed: portable engine without PATH, trusted existing ZIP extraction, override containing spaces, missing engine, mismatched version.
- Actual Godot 4.8 discovered; launcher headless regression: 23 PASS / 0 FAIL.
- Freshly extracted source ZIP: launcher diagnosis and 23 gameplay checks passed; owner GUI launch remains untested, no owner machine access.

## First graphical runs · 2027-01-02

[Route sketch](screenshots/route.svg) · [Cell 3](screenshots/first-cell.png) · [Interception](screenshots/intercept.png) · [Hit](screenshots/first-person.png) · [Extraction](screenshots/extraction.png)

Both scripted runs took 3 → 2 → 1 → exit. [Keep moving](screenshots/evade-result.png) finished with zero shots and kills in 12 displayed seconds. [Turn and fire](screenshots/combat-result.png) finished with two shots and one elimination in 13. Times are truncated by the HUD. Both choices count. This does not evaluate human input feel or balance.

The [capture script](capture.gd) uses both cameras, simulated movement and firing, and saves the unedited viewport. Godot 4.8 ran on Xorg with Mesa software rendering. Use a graphical display and a fresh output directory. From the repo root with GODOT_BIN set to the engine path if needed, run

```bash
export E01_FRAMES="$(mktemp -d)"
game="$PWD/experiments/e01-survival-loop"
for mode in fight evade; do
    "${GODOT_BIN:-godot4}" --path "$game/game" --audio-driver Dummy --fixed-fps 20 --disable-vsync --script "$game/capture.gd" -- "--$mode" || break
done
```
