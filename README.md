# aiGamJam · Browser Edition

**Planning branch** · [Start here](START_HERE.md) · [Design walkthrough](project/walkthrough.md) · [Target and setup](setup/environment.md) · [Latest handoff](turnover/current.md)

An original browser game for a high-end Linux laptop. First decide what should feel great to play. Then prove the smallest version runs well in a browser. There is no game build or public URL yet.

Measure a future demo with [browser quality checks](setup/browser-quality.md). Use [private demo delivery](release/browser-demo.md) to provide the playable link.

## Inherited workspace
Start at [START_HERE.md](START_HERE.md). This engine-neutral skeleton uses ICM principles with research-derived, evidence-gated QA.
The original upstream skill is preserved under [vendor/icm-architect](vendor/icm-architect/README.md), including its MIT notice. [Upstream provenance](vendor/UPSTREAM.md).
Use a fresh branch from **skeleton** for a new game. Never merge game-specific assets or decisions into skeleton; selectively promote validated generic improvements. Project-specific profiles belong on separate branches. In the aiGamJam repository, main is the active competition project; game-jam-2027 is its initial checkpoint. Clone from GitHub and run `git branch -a` to locate branches.
Run `python3 _tools/workspace_check.py` for deterministic link and registry checks. It does not certify gameplay, licenses, QA or model behavior.

Workspace navigation and complete inventory: [INVENTORY.md](INVENTORY.md). See [tools](_tools/CONTEXT.md) for headless graph generation and optional verification; Docker is not a prerequisite.
