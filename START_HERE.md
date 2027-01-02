# Start here

**Asset work** · Use the [refinement workflow](quality/asset-refinement.md) and [iteration record](_templates/asset-iteration.md) alongside the [visual comparison procedure](quality/visual-comparison.md).

**2 January 2027 · [Frame 19 before and after](experiments/inspection/finish.md)** · Both assemblies show the fitted grip. Compare the top and underside in both light setups. [Version and model credits](experiments/inspection/gallery.md#plan-and-ai-attribution).

**Earlier review** · The owner rejected the realism shown in the three supplied screenshots. The later Frame 19 is the comparison baseline. It has no R2 approval. The optional parts preview passed the virtual display retest and remains separate from the default.

Open the [frame history and owner review](experiments/inspection/gallery.md) or browse the [earlier 88 Godot screenshots](experiments/inspection/studio-gallery.md). Use `bash preview-glock.sh --frame` for the fitted frame and `bash preview-glock.sh --motion` for the review build. [Controls and 42-piece record](experiments/inspection/parts02.md).

**Frame 19 · 2027-01-02 · experimental only.** Open the fitted display with `bash preview-glock.sh --frame` or the full assembly with `bash preview-glock.sh`. [Fit procedure, render and checks](experiments/inspection/frame19.md). The 16,400-triangle Frame retains both texture maps. Headless Godot checks passed, including focus, F8, spread and return. The other 41 pieces match the prior audit. The original fit renders use Blender. The optional review now has virtual X11 screenshots. Physical GPU performance and acceptance of the fitted frame remain open.

**Archived Trial 01.** [Earlier 19,000-triangle study](experiments/inspection/trial-01.md) and [historical replay](experiments/inspection/frame-sop.md). Its Godot screenshots and live test results apply to that revision only.

**Experimental branch.** Use the [Blood zombie plan](experiments/blood-zombie/CONTEXT.md) and [branch turnover](turnover/current.md). Confirm the Git branch is experimental before any write or publish. Do not merge or push to main. The standard steps below still apply.
1. Open [CONTEXT.md](CONTEXT.md). Route incoming transcripts, articles or research material directly to [research intake](research/CONTEXT.md) instead of default gameplay work in this session; independent game work continues; no special phrase is required. For game development, read the [project profile](project/profile.md).
2. Run `python3 _tools/workspace_check.py` from the repository root if a shell is available. Requires Python 3 and Git; no third-party packages. For complete discovery rather than task reading, use [inventory](INVENTORY.md).
3. Read only the contract for your task. For a new workstation use [setup](setup/CONTEXT.md); for QA use [quality](quality/CONTEXT.md).
4. For game development, read [current state](project/current-state.md). If the concept is undecided, run a small gameplay experiment with [the experiment contract](experiments/CONTEXT.md). Do not choose an engine before testing export feasibility.
   For a browser game, follow the [browser workflow](quality/browser-games.md) for the export trial and subsequent changes. For a fault, go directly to [symptoms and repairs](quality/browser-fixes.md).
5. Before continuing existing work, read the current handoff via [turnover](turnover/CONTEXT.md).
6. Record evidence and state at meaningful milestones, before handoff or anticipated resource exhaustion; follow [turnover freshness gate](turnover/CONTEXT.md) before publishing checkpoints. Do not leave all checkpoint publication until session exit. A failed check or unresolved prerequisite returns to the relevant earlier stage; never pretend it passed.
