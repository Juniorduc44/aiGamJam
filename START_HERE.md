# Start here

G01.3 plan · 2027-01-02 · experimental only. Owner feedback: last two frame iterations lack visible progress. [R2 comparison plan](experiments/inspection/realism-progress-plan.md) and [VR 0.2](quality/visual-realism.md) require meaningful, locked before/after evidence and reference appearance review. R2 target not accepted; current G01.2 build unchanged. Next: freeze baseline and build comparison evidence, with separate Blood art-data experiment. Run `bash preview-glock.sh`; character lab stays default.

**Experimental branch.** Use the [Blood zombie plan](experiments/blood-zombie/CONTEXT.md) and [branch turnover](turnover/current.md). Confirm the Git branch is experimental before any write or publish. Do not merge or push to main. The standard steps below still apply.
1. Open [CONTEXT.md](CONTEXT.md). Route incoming transcripts, articles or research material directly to [research intake](research/CONTEXT.md) instead of default gameplay work in this session; independent game work continues; no special phrase is required. For game development, read the [project profile](project/profile.md).
2. Run `python3 _tools/workspace_check.py` from the repository root if a shell is available. Requires Python 3 and Git; no third-party packages. For complete discovery rather than task reading, use [inventory](INVENTORY.md).
3. Read only the contract for your task. For a new workstation use [setup](setup/CONTEXT.md); for QA use [quality](quality/CONTEXT.md).
4. For game development, read [current state](project/current-state.md). If the concept is undecided, run a small gameplay experiment with [the experiment contract](experiments/CONTEXT.md). Do not choose an engine before testing export feasibility.
5. Before continuing existing work, read the current handoff via [turnover](turnover/CONTEXT.md).
6. Record evidence and state at meaningful milestones, before handoff or anticipated resource exhaustion; follow [turnover freshness gate](turnover/CONTEXT.md) before publishing checkpoints. Do not leave all checkpoint publication until session exit. A failed check or unresolved prerequisite returns to the relevant earlier stage; never pretend it passed.
