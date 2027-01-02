# Experiments — discover fun

For a browser build, use a [repeatable scene](../quality/browser-games.md) and isolate faults with the [repair guide](../quality/browser-fixes.md).
For an asset created or revised within an experiment, follow [asset refinement](../quality/asset-refinement.md).

G01 · 2027-01-02 · experimental only. [Parts studio](../experiments/inspection/CONTEXT.md) runs with `bash preview-glock.sh`. Character lab remains the default. Godot checks, studio F8 capture, X11 renders and Blood VM curve checks passed. Original GLB unavailable, simplified display internals, native Blood and hardware performance unverified. Next step is owner visual review.

## Inputs
- Reference: `../project/profile.md`
- Reference: `../_templates/experiment.md`
## Process
1. Copy the template into an experiment record, specify hypothesis and measurable/observable fun criteria.
2. Build the smallest playable test. Test movement, feedback, camera, combat or a loop only as needed.
3. Playtest; record actual time, defects, observations and human feedback.
4. If not fun or unstable, modify/retest or archive with rationale. If promising, request approval to integrate; do not silently turn a test into production design.
## Outputs
One self-contained record per experiment with links to code/build and playtest evidence; no empty speculative stages.
## Check
Owner validates the fun hypothesis after playing; decision can be pass, iterate, archive, or not tested. A code build passing is not evidence of fun.

Active experiment — [Blood zombie observation](blood-zombie/CONTEXT.md).
