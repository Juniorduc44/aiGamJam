# Experiments — discover fun
For mechanics work, select the next [foundation iteration](foundation-plan.md) and use the [diagnostic procedure](foundation-testing.md).

For a browser build, use a [repeatable scene](../quality/browser-games.md) and isolate faults with the [repair guide](../quality/browser-fixes.md).
For an asset created or revised within an experiment, follow [asset refinement](../quality/asset-refinement.md).

## Inputs
- Reference: `../project/profile.md`
- Reference: `../_templates/experiment.md`
## Process
1. Copy the template into an experiment record, specify hypothesis and measurable/observable fun criteria.
2. Build the smallest playable test. Test movement, feedback, camera, combat or a loop only as needed.
3. Playtest; record actual time, defects, observations and human feedback. When F8 exports are available, follow [log evaluation](../analysis/CONTEXT.md) before deciding what to retest.
4. If not fun or unstable, modify/retest or archive with rationale. If promising, request approval to integrate; do not silently turn a test into production design.
## Outputs
One self-contained record per experiment with links to code/build and playtest evidence; no empty speculative stages.
## Check
Owner validates the fun hypothesis after playing; decision can be pass, iterate, archive, or not tested. A code build passing is not evidence of fun.

For this jam only, route prior mechanics inspiration through [prior mechanics reference](prior-mechanics-reference.md) before creating an experiment.

Playable experiments — [E01 extraction](e01-survival-loop/CONTEXT.md) · [E02 firing range](e02-range/CONTEXT.md).
