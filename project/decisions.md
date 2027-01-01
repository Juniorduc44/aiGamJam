# Decisions
Keep dated owner direction separate from implementation proposals. Final game design remains open.

- 2027-01-02 — Use zombieSurvival as read-only design reference for candidate mechanics; no prior game-specific code/assets/levels imported. Fresh implementation is the default; any general-purpose reuse needs eligibility and provenance review. See [reference](../experiments/prior-mechanics-reference.md). Status: active workspace guardrail, game concept remains open.

- 2027-01-02 — Owner prefers Godot first and prioritizes enjoyable gameplay over fidelity. Implement original scoped E01 with provisional engine choice; [environment evidence](../setup/environment.md). Unreal/MetaHuman are optional later experiments, not dependencies. Working title and recover/extract mechanic chosen as test hypothesis, not locked game design.

- 2027-01-02 — Owner prefers their Glock as the first imported weapon-art candidate, rather than an unrelated generic replacement. Exact file and provenance must be identified; confirm rights and jam general-purpose asset eligibility before including it. No import or old game code reuse performed. Later weapon-mechanics improvements are independent game development. Status: candidate preference recorded, import pending review.

- 2027-01-02 — The owner wants the extraction objective with skill-based choices to evade, outrun or fight infected. Preserve item and actor identity, regional hit registration, injury, sensory reactions and the ability to diagnose encounters. [Measured reference](../experiments/zombie-survival-study.md). The [two-observer test](../experiments/extraction-mechanics-qa.md) is a proposal. The prior Glock asset path was located on experimental and added to the [registry](../competition/asset-registry.md). Reuse remains unresolved.

- 2027-01-02 — The owner wants the [README](../README.md) to follow development visually. Preserve earlier screenshots in each experiment. For each playable milestone show the choice, a real frame, the tested result and the next question. Evasion and combat are equally valid. Extraction remains provisional. Test character and weapon functionality in a firing range before expanding levels.

- 2027-01-02 — Firing range first. Different play styles remain equally valid. Keep the [revision 0.1 implementation map](../experiments/e02-range/CONTEXT.md) current. No approval assumed for progression, scoring or publication.

- 2027-01-02 — Keep the root [play.sh](../play.sh) current for each playable update. Include the version and default scene in its header and commit subject, print the version at launch and test the no-argument route. Expose optional previews beside it, including [preview-glock.sh](../preview-glock.sh). Keep packaged commands consistent.
