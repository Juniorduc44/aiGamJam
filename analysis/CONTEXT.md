# Playtest log evaluation

## Inputs
Use this route when a playtest ZIP arrives, after F8 during a measured [experiment](../experiments/CONTEXT.md), or when investigating a gameplay regression. Routine startup needs no private logs. Choose a question first, such as whether each lethal hit earns exactly one kill.

For zombie detection, compare [the rules](../experiments/e02-range/foundation.md#zombie-detection) with actor cue, visible part, corner index (−1 for center or no part), awareness, lock, range and memory. The perception metrics count recorded samples and verified attack starts. Samples are transitions, so counts cannot measure time visible. Older exports lack these fields.

For [navigation](../experiments/awareness-navigation.md), compare each observer's last sensed goal with route mode, waypoint and actual movement. The navigation summary counts plans and stall transitions. A closed gate can produce several unreachable plans during one stall. No recovery is expected if the drill ends or search expires first. Older reports lack this instrumentation.

## Process
For the [player checklist](player-progress.md), run `python3 _tools/evaluate_logs.py --progress` whenever owner ZIPs arrive or a player review resumes. Check the private logs/playtest-progress.md for cumulative actions. The steps below apply per archive.
From the repository root run `python3 _tools/evaluate_logs.py`. It reads the top level of `logs/`. Pass a ZIP or directory path to narrow the run or use another launch location. F9 opens the active folder. Add `--json` for structured output. For a private local snapshot use `python3 _tools/evaluate_logs.py --json > logs/evaluation.json` when that directory exists. The shell replaces that snapshot on rerun.

```mermaid
flowchart TD
 A[Playtest question or new ZIP] --> B{F8 evidence available?}
 B -- No --> C[Record NOT_TESTED and run the relevant drill]
 C --> D[Export F8 and locate with F9]
 D --> E[Run evaluator]
 B -- Yes --> E
 E --> F{Archive and recorded checks pass?}
 F -- No --> G[Isolate failed ZIP and inspect exporter or rule]
 G --> H{Can reproduce or correct?}
 H -- Yes --> D
 H -- No --> I[Record blocker and continue independent checks]
 F -- Yes --> J{Question covered?}
 J -- No --> C
 J -- Yes --> K[Compare equivalent runs and player feedback]
 K --> L{Confirmed requirement violation?}
 L -- Yes --> M[Link evidence to QA and reproduce after fix]
 M --> D
 L -- No --> N[Record observation or open review in experiment]
 N --> O{Material change?}
 O -- Yes --> P[Update project state and turnover]
 O -- No --> Q[Keep local evidence]
```

Apply the branches per archive. Exit 0 means recorded consistency checks passed, 1 means at least one failure, 2 means no input or usage error. Keep valid sessions available while investigating failures. For repeated failures follow [autonomous continuation](../_shared/autonomous-continuation.md). Inspect the [exporter](../experiments/e01-survival-loop/game/scripts/report.gd) before changing a rule. Retest via the [tool contract](../_tools/CONTEXT.md) and [fixtures](../_tools/test_evaluate_logs.py).

## Outputs
For the [foundation drills](../experiments/e02-range/foundation.md), check visited drills, windups, landed and evaded strikes, item transfers and per-life identity. Compare F02 independent evidence across exports without treating multiple sessions as a continuous attempt.
For [F02](../experiments/e02-range/crawl.md), report F02_checks and missing actions across the session. For F01 report independent observations alongside ordered progress.
For [F01](../experiments/e02-range/clearance.md), check F01_steps for the latest attempt in the export. Archive PASS alone does not establish completion. Record missing steps and player feedback separately.
Use the [evaluation standard](evaluation-standard.md) and [first review](range-review.md). Keep ZIPs, session identifiers and generated JSON private in ignored logs/. Record only reviewed findings alongside the experiment. For a confirmed defect use the relevant [QA category](../quality/CONTEXT.md). Follow [turnover](../turnover/CONTEXT.md) for material evidence or changed next actions.

## Check
A reader can trace each conclusion to a mode, export, metric and scope, distinguish missing coverage from failure and identify the next drill. No automatic QA dispositions or design approvals.

## Compact prop follow-up

With presentation telemetry the evaluator compares live shot and dry audio totals with decisions. Use aimed_shots for committed aimed fire. aim_sampled only represents sampled frames and can miss a short hold. Compare last_rounds, interrupted_reloads and mechanical_audio separately. A rapid reset or swap can interrupt a delayed effect. Older exports lack some of these fields. Review the [compact prop cases](../experiments/compact-prop-plan.md) and [player pass](../experiments/e02-range/foundation.md#player-pass) before deciding what to repeat.
