# Prior mechanics reference — design-only, not an import
Date: 2027-01-02
Source: [Juniorduc44/zombieSurvival](https://github.com/Juniorduc44/zombieSurvival), prior Range 01 v0.8.1c (Hunt), README and [verification notes](https://github.com/Juniorduc44/zombieSurvival/blob/main/docs/testing-v0.8.1.md). Source tree identifier b204f03ab2d4cd03eb7e6d882a00171ec4588be1.
**Start with the [source study and hit trace](zombie-survival-study.md) and [extraction QA sheet](extraction-mechanics-qa.md).** The study adds source inspection, a main-branch headless regression and a focused experimental probe to the initial README review below. No earlier game code, assets, levels, saves or tests were imported into the jam project.

## Eligibility gate
The competition requires a genuinely new game begun within the jam; earlier prototypes, levels, game-specific content and reskins are ineligible. General-purpose reusable systems may qualify if licensed and disclosed. For this project default to new implementation and fresh scenes, art, data and progression. Do not copy from prior game code unless an isolated general-purpose component has an explicit provenance and rights record, the official rule clearly permits its reuse, and the owner approves; ask organizers in #submission-support when ambiguous, without sharing links or files there. Record substantial reuse and credits. User ownership alone does not establish competition eligibility.

## Candidate experiment queue (not a committed game design)
| Hypothesis | Prior reference concept | Fresh test and success evidence |
|---|---|---|
| E01 Camera and locomotion | First person / orbit, directional movement and stance | New empty test scene, independently written shared player controller, both views, smooth switch, no jump in state, collision/clipping checks; owner evaluates comfort and responsiveness. |
| E02 Interaction and weapon feedback | Pickup, switching, ammo/reload, shot feedback | New abstract props and temporary test visuals; confirm state transitions, reliable input and readable feedback; owner evaluates feel. |
| E03 Enemy awareness | Sight, hearing, alert attribution and loss of contact | Original placeholder opponent and level; test observable notice, investigate, disengage and reset; inspect debug state with deterministic tests. |
| E04 Pursuit and survival | Route finding, last-known position, dodge and counterattack, restart | New controlled arena, original state machine and movement; test obstacle routing, escape, re-entry and distinct outcome; evaluate repeated play. |
| E05 Result and telemetry | Combat outcomes, travel and recent actions | New session-local metrics and test logs, clear beginning/end and retry; no previous save schema or personal logs copied. |

Current direction after E01: owner favors extraction with manual evasion and running combat. The proposed next test combines the smallest parts of E02–E05 needed to explain one route opening. See X01–X16 on the [QA sheet](extraction-mechanics-qa.md). The remaining cases preserve the wider backlog. Balance, exact settings and promotion to a full game remain open.

## Verification
Start from a new project and commit each new implementation during the allowed period. Use the [experiment contract](CONTEXT.md), [competition rules](../competition/rules.md) and [QA register](../quality/register/CONTEXT.md). Prior test counts are source-reported, not transferable to this game. Build fresh regression tests and human playtest evidence for each accepted experiment.
