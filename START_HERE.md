# Start here

BZ02 · 2027-01-02 · experimental only. [Infected worker](experiments/blood-zombie/worker.md) runs with `bash play.sh --worker`. Blender GLB, 19 regions, walk in place, chest hit and recovery, F8 snapshot and X11 captures checked. [VR 0.3 build sheet](quality/asset-build.md) sets trial budgets. Studio lighting updated. Next review shoulder seams and foot contact, then test gameplay camera and crowd performance when authorized. R2 acceptance remains open. Main unchanged.

**Experimental branch.** Use the [Blood zombie plan](experiments/blood-zombie/CONTEXT.md) and [branch turnover](turnover/current.md). Confirm the Git branch is experimental before any write or publish. Do not merge or push to main. The standard steps below still apply.
1. Open [CONTEXT.md](CONTEXT.md). Route incoming transcripts, articles or research material directly to [research intake](research/CONTEXT.md) instead of default gameplay work in this session; independent game work continues; no special phrase is required. For game development, read the [project profile](project/profile.md).
2. Run `python3 _tools/workspace_check.py` from the repository root if a shell is available. Requires Python 3 and Git; no third-party packages. For complete discovery rather than task reading, use [inventory](INVENTORY.md).
3. Read only the contract for your task. For a new workstation use [setup](setup/CONTEXT.md); for QA use [quality](quality/CONTEXT.md).
4. For game development, read [current state](project/current-state.md). If the concept is undecided, run a small gameplay experiment with [the experiment contract](experiments/CONTEXT.md). Do not choose an engine before testing export feasibility.
5. Before continuing existing work, read the current handoff via [turnover](turnover/CONTEXT.md).
6. Record evidence and state at meaningful milestones, before handoff or anticipated resource exhaustion; follow [turnover freshness gate](turnover/CONTEXT.md) before publishing checkpoints. Do not leave all checkpoint publication until session exit. A failed check or unresolved prerequisite returns to the relevant earlier stage; never pretend it passed.
