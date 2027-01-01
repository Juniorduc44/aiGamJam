# Current state
[Log evaluation](../analysis/CONTEXT.md) is available for both E02.03 modes. [First range review](../analysis/range-review.md) verified four session kills and two current drill kills. Moving-target shots and incoming strikes still need capture.
Status: E01 original Godot prototype implemented; first/third person, hitscan, pursuit, cell recovery and extraction. Engine priority: Godot, provisional pending target export. Working name Dead Signal is not final.
[E02 range](../experiments/e02-range/CONTEXT.md) is the E02.03 default via `bash play.sh`. [Local preview](../preview-glock.sh) is optional. 64 proxy assertions passed. Next action — inspect Glock grip and alignment in the graphical range, test moving hits and evasion by hand, then decide which behaviors belong in a larger arena. [E01](../experiments/e01-survival-loop/playtest.md) runs via `bash play.sh --extraction`.
Evidence: [environment](../setup/environment.md), [playtest record](../experiments/e01-survival-loop/playtest.md), [competition constraints](../competition/rules.md), [QA register](../quality/register/CONTEXT.md). 23 headless tests pass; human fun and target export NOT_TESTED / BLOCKED.
Prior mechanics: [source study and four-hit trace](../experiments/zombie-survival-study.md) and [candidate experiment queue](../experiments/prior-mechanics-reference.md). The owner wants functional body parts, per-item and actor identity, attributable hits, awareness and evasion around extraction. First subset implemented only in the range. No earlier game code or assets reused.

Portable launcher: 6 fixture checks and 23 gameplay checks passed. Owner GUI still untested. Preferred first imported weapon-art candidate: owner’s Glock; Alder House model path located, original provenance, rights and competition eligibility pending, private local preview verified. See [asset registry](../competition/asset-registry.md).

The range discovers the verified original at `.local-assets/avigora.glb` before cache and repository lookup. Explicit `GLOCK_GLB` overrides discovery. The model stays outside Git and distribution. Godot loaded 96 meshes and passed 65 range checks.

E02.03 adds six trainers, feedback and F8/F9. Four report round trips passed. Next build local records for distance, kills, accuracy, time and successful extraction. Private asset preview only.
