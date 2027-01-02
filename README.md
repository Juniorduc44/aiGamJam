# EXTRACTION · Browser Edition

![Round One gameplay on a rainy London street with the M4, infected, three cases and extraction marker](experiments/extraction/Extraction_Round_1.jpg)

**Round One** · [Open the original gameplay screenshot](experiments/extraction/Extraction_Round_1.jpg) · [Play locally](experiments/extraction/README.md) · [Start here](START_HERE.md) · [Latest handoff](turnover/current.md)

Captured in the first playable browser build on 2 January 2027, before combat feedback, Crosshair Studio and the arcade scoreboard. The cloud browser used software rendering. [1440p at 60 FPS](setup/browser-quality.md) remains a target for hardware testing.

## Inherited workspace
Start at [START_HERE.md](START_HERE.md). This engine-neutral skeleton uses ICM principles with research-derived, evidence-gated QA.
The original upstream skill is preserved under [vendor/icm-architect](vendor/icm-architect/README.md), including its MIT notice. [Upstream provenance](vendor/UPSTREAM.md).
Use a fresh branch from **skeleton** for a new game. Never merge game-specific assets or decisions into skeleton; selectively promote validated generic improvements. Project-specific profiles belong on separate branches. In the aiGamJam repository, main is the active competition project; game-jam-2027 is its initial checkpoint. Clone from GitHub and run `git branch -a` to locate branches.
Run `python3 _tools/workspace_check.py` for deterministic link and registry checks. It does not certify gameplay, licenses, QA or model behavior.

Workspace navigation and complete inventory: [INVENTORY.md](INVENTORY.md). See [tools](_tools/CONTEXT.md) for headless graph generation and optional verification; Docker is not a prerequisite.
