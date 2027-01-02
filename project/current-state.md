# Current state
[Log evaluation](../analysis/CONTEXT.md) is available for both E02.03 modes. [First range review](../analysis/range-review.md) verified four session kills and two current drill kills. [Second review](../analysis/foundation-review.md) confirms moving-target contacts. Incoming strikes remain untested. Owner prioritizes character, asset and enemy foundations before game design.
Status: E01 original Godot prototype implemented; first/third person, hitscan, pursuit, cell recovery and extraction. Engine priority: Godot, provisional pending target export. Working name Dead Signal is not final.
[E02 range](../experiments/e02-range/CONTEXT.md) is the E02.03 default via `bash play.sh`. [Local preview](../preview-glock.sh) is optional. 64 proxy assertions passed. The [graphics lab](../setup/graphics.md) reproduced the F00 sequence through X11. [F01](../experiments/e02-range/clearance.md) is playable on 4. Automated replay passed 19/19. Owner ZIP reviewed. The hold and guided third-person repeat remain open. Taps now advance the guide. [F02](../experiments/e02-range/crawl.md) is playable on 5. Owner 12 of 14. Check direct Z rises under cover and in the open next. Keep F00 as the graphical regression control. Graphical grip, evasion and movement checks remain open. [E01](../experiments/e01-survival-loop/playtest.md) runs via `bash play.sh --extraction`.
Evidence: [environment](../setup/environment.md), [playtest record](../experiments/e01-survival-loop/playtest.md), [competition constraints](../competition/rules.md), [QA register](../quality/register/CONTEXT.md). 23 headless tests pass; human fun and target export NOT_TESTED / BLOCKED.
Prior mechanics: [source study and four-hit trace](../experiments/zombie-survival-study.md) and [candidate experiment queue](../experiments/prior-mechanics-reference.md). The owner wants functional body parts, per-item and actor identity, attributable hits, awareness and evasion around extraction. First subset implemented only in the range. No earlier game code or assets reused.

Portable launcher: 6 fixture checks and 23 gameplay checks passed. Owner GUI still untested. Preferred first imported weapon-art candidate: owner’s Glock; Alder House model path located, original provenance, rights and competition eligibility pending, private local preview verified. See [asset registry](../competition/asset-registry.md).

The range discovers the verified original at `.local-assets/avigora.glb` before cache and repository lookup. Explicit `GLOCK_GLB` overrides discovery. The model stays outside Git and distribution. Godot loaded 96 meshes and passed 65 range checks.

E02.03 adds six trainers, feedback and F8/F9. Four report round trips passed. Backlog — build local records for distance, kills, accuracy, time and successful extraction. Private asset preview only.

[Private VNC probe](../setup/graphics.md#vnc-feasibility--2027-01-01-utc) verified local framebuffer data and keyboard input. No viewer service active.

[Display review](../setup/graphics.md#display-review) recorded repeated turns and timing. Viewer aim remains unverified. OpenGL remains the F01 route.

[R005](../research/sources/R005.md) rules out simple scaling for this VNC probe. Keep direct X11 for F01.
