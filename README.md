# Reusable game development workspace
Start at [START_HERE.md](START_HERE.md). This engine-neutral skeleton uses ICM principles with research-derived, evidence-gated QA.

**Browser games** · [Development and test flow](quality/browser-games.md) · [Find and fix a fault](quality/browser-fixes.md) · [Offline checker](_tools/browser_game_check.py)

The original upstream skill is preserved under [vendor/icm-architect](vendor/icm-architect/README.md), including its MIT notice. [Upstream provenance](vendor/UPSTREAM.md).
Use a fresh branch from **skeleton** for a new game. Never merge game-specific assets or decisions into skeleton; selectively promote validated generic improvements. Project-specific profiles belong on separate branches. In the aiGamJam repository, main is the active competition project; game-jam-2027 is its initial checkpoint. Clone from GitHub and run `git branch -a` to locate branches.
Run `python3 _tools/workspace_check.py` for deterministic link and registry checks. It does not certify gameplay, licenses, QA or model behavior.

Workspace navigation and complete inventory: [INVENTORY.md](INVENTORY.md). See [tools](_tools/CONTEXT.md) for headless graph generation and optional verification; Docker is not a prerequisite.
