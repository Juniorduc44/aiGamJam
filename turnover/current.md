# Turnover 007
Date: 2027-01-02 · aiGamJam main · previous confirmed remote main e0f320699b880e8464c2029d2164b235ec541c32399eb421778c3232ceb96aee.

Start at [START_HERE](../START_HERE.md). [Current state](../project/current-state.md) · [decisions](../project/decisions.md) · [competition constraints](../competition/rules.md).

**Owner direction.** Keep the extraction idea. Let manual evasion, timing and running combat open routes around infected. Recover the behavior and testability of individual items, moving hit regions, enemy awareness and kill attribution. Final title and full design remain open.

**Completed.** [Source study and trace](../experiments/zombie-survival-study.md) covers main and experimental with evidence limits. The older main suite passed 701 checks across 35 invocations in a separate directory. An isolated 13-check experimental probe exposed differences between raw and applied contact damage and between attack and event IDs. No old content, logs or gameplay code imported. The [Avigora model path](../competition/asset-registry.md) was located. Its binary and original permissions remain unverified.

**Range.** [E02](../experiments/e02-range/CONTEXT.md) now runs with `bash play.sh --range`. 64 assertions passed plus a separate GLB fixture check. Next verify the actual model privately, moving-target aim and how readable pursuit feels. Session history only. Do not infer approval of the full mechanics sheet. Extraction is provisional. Keep evasion viable. [Six screenshots and two scripted wins](../experiments/e01-survival-loop/playtest.md) document E01. Update the [visual overview](../README.md) as each experiment changes.

**Later extraction integration.** Use [X01–X16](../experiments/extraction-mechanics-qa.md) to build and test a two-observer encounter with one contested cell, a quiet route and a dodge opportunity. Start with identities and a shot trace. Check damage per contact and link every defeat back to one lethal attack. Preserve zero-kill extraction. X17–X30 retain the wider backlog. Partial evidence from the range does not close full extraction cases.

**Baseline.** [E01](../experiments/e01-survival-loop/CONTEXT.md) unchanged. Launch via `bash play.sh` at clone or extracted playtest ZIP root. Repeated 23 gameplay and five launcher checks successfully. Owner graphical test pending. Windows export still blocked on matching templates. See [environment](../setup/environment.md) and [playtest record](../experiments/e01-survival-loop/playtest.md). Docker runtime and cross-model behavior remain untested.

Use the [turnover gate](CONTEXT.md) and [tool contract](../_tools/CONTEXT.md) at the next material checkpoint. Keep project content on main and the generic skeleton separate.
