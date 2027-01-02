# Deterministic tools and workstream state
Inputs: current Git worktree, declared task and acceptance criteria. Registry: [registry.json](registry.json). Select tools through [execution routing](../_shared/execution-routing.md); verify unfamiliar tools using [verification](../_shared/tool-verification.md).
- [Navigation comparison](../experiments/awareness-navigation.md) uses the [native lab](navigation_lab.gd). For optional GUT, GdUnit4, Beehave and LimboAI trials see [private setup and limitations](verification/navigation-addons.md).
- Graphical testing: [private GPU lab](../setup/graphics.md). Check the renderer, recorded actions and rendered evidence.
- Playtest evidence: [evaluation route](../analysis/CONTEXT.md), `python3 _tools/evaluate_logs.py`. Private inputs are optional and separate from structure checks.
- For browser games use the [offline checker](browser_game_check.py), [run template](../_templates/browser-run.json) and [result guide](../quality/browser-games.md). The optional [frame sampler](browser_frames.mjs) runs inside the game.
- Structure: `python3 _tools/workspace_check.py`.
- Graph: `python3 _tools/workspace_graph.py --check`; to inspect interactively, `python3 _tools/workspace_graph.py --html /tmp/workspace-graph.html`; JSON via `--json /tmp/workspace-graph.json`. [Inventory and graph](../INVENTORY.md) are opt-in context. Keep generated snapshots private unless approved.
- Research identity: [research intake](research_intake.py), follow [research contract](../research/CONTEXT.md).
- Parallel/deferred decisions: [workstream state](workstream.py), run `python3 _tools/workstream.py --help`. Keep one workstream state in its own worktree under ignored .workstreams/; record task, base, inputs, outputs, last check, next action, owner, scope, decisions, alternatives/consequences/dependencies; use atomic writes and one writer per stream. No credentials. Persist before handoff, publish only sanitized summaries through turnover. The tool classifies provided facts; it does not decide authority or genuinely run parallel agents.
- Optional Docker: [disposable test procedure](verification/CONTEXT.md).
Check: `python3 -m unittest discover -s _tools -p 'test_*.py'`; inspect actual result and limitations. No mandatory third-party dependency or API access.

## Publishing a recoverable checkpoint
Follow [turnover freshness](../turnover/CONTEXT.md). Stage only reviewed authorized changes; run `python3 _tools/checkpoint.py record --kind material --reason "Describe change and next action"` (or nonmaterial, handoff, partial). Stage the resulting receipt with `git add turnover/checkpoint.json`. Run `python3 _tools/workspace_check.py --checkpoint` and correct failures before commit/push. This checks exact staged bytes, mode/path and receipt; it does not determine semantic materiality. Repeat after any subsequent staged change. No automatic commit or push, no mandatory paid service.

Run the optional [first-frame probe](browser_time_check.mjs) against a project adapter after start and resume. Test the probe with `node --test _tools/test_browser_time_check.mjs`. See [time, input and sound](../quality/browser-fixes.md).
