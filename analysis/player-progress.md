# Player progress · any order

Open `logs/playtest-progress.md` with the editor. The [root launcher](../play.sh) refreshes this private checklist after F8 when Python 3 is available. F9 opens the folder. Play any drill, in any order, across as many sessions as needed. Keep the ZIPs in logs. The checklist is rebuilt from those files and replaces its own contents. Keep personal notes separately.

For ZIPs copied in manually, an already running older build, or a preview without the root launcher, Codex runs `python3 _tools/evaluate_logs.py --progress` from the repository root on review. No background service or uploads. A new launch picks up the new telemetry.

```mermaid
flowchart TD
 A[F8 from root or manual ZIP review] --> B[Validate every ZIP]
 B --> C[Keep the newest valid snapshot per session]
 B --> D[Report invalid archives separately]
 C --> E[Separate extraction and lab runs]
 E --> F[Match actions within each attempt]
 F --> G[Combine independent checks across sessions]
 G --> H[Refresh private checklist with event references]
 H --> I{Needs player judgment?}
 I -- Yes --> J[Collect G06 and F15 feedback]
 I -- No --> K[Review gaps or reproduce mismatches]
```

The [rules](../_tools/playtest_progress.py) use the [F8 standard](evaluation-standard.md). Each check names a session and the event sequence of its evidence. The JSON report also includes action keys, remaining keys and per-session results. New lab and headless runs are tagged. Legacy exports have no reliable origin marker. Keep older automated reports out of the player folder. Legacy dummy audio reports are excluded conservatively. A missing mark can mean missing telemetry. Aim, reload, gate and damage credit depend on outcomes. A warning, dash and miss must identify the same strike. A no-fire circuit requires a reset to establish the boundary. The optional clearance guide remains an ordered test. Sound quality, feel, prediction and QA decisions require review.

## Initial review · 2027-01-02

Four owner E02.03 archives passed. The first four reports credited 26 of 88 actions. First three drills 9/11, clearance 5/7 including the accepted partial trial, crawl 12/14. Try Z from prone under orange and again in the open whenever convenient. The older compact preview lacked assembly telemetry. Its mesh count alone cannot confirm the new slide or sights. This is a historical snapshot. Use the current local checklist for what remains.

Codex verified two cumulative saves with the root launcher in an isolated copy on NVIDIA X11. One session, second export, 12 checks. The virtual lab used dummy audio. A separate headless replay matched both circuit branches and all nine course movement markers. Neither test contributed player credit. [Automated controls](../_tools/test_playtest_progress.py) include mismatched strikes, cross-attempt false positives, pickup identity and automation exclusion.

[Foundation field sheet](../experiments/e02-range/foundation.md) · [Compact prop plan](../experiments/compact-prop-plan.md) · [Evaluation route](CONTEXT.md)

**Next owner export.** A fifth legacy session arrived during implementation. The 252.836 second report passed. It recorded twelve Crossing contacts including seven after depletion, two lethal head contacts in Listeners, two missed swings, no dash, four dry clicks and a 0 to 12 reload. The first-person standing shot was recoverable from the same life’s pose and posture history. Five more actions brought coverage to 31/88. No credit for a timed dash or for aim quality. These are action observations across builds, not certification of the latest game.

**Low sweep follow-up.** The [new Solo and Pair trial](../experiments/e02-range/foundation.md#f12-follow-up--prone-and-repeated-attacks) adds three checks. The 31 earlier checks remain credited, now out of 91. A high miss after going prone, a low contact while prone and a low miss with at least half a metre of horizontal movement while prone are separate observations. They can come from different sessions. Attack height, actor, life and strike must match within each observation. This trial cannot be recovered from the older high-only reports.
