# Turnover — freshness and early recoverable checkpoints
## Inputs
- Working: [project state](../project/current-state.md), [decisions](../project/decisions.md), [current turnover](current.md).
- Reference: [autonomous continuation](../_shared/autonomous-continuation.md), [checkpoint tool](../_tools/checkpoint.py).

## Process
1. On starting work, inspect the current turnover and only relevant contracts. Keep workstream state current as decisions, blockers and test results occur, not only at the end of a session.
2. At every material milestone, meaningful verified result, change of dependency/next action, blocked task or handoff, persist a concise turnover and project state promptly. Do not defer all bookkeeping until credits/time are nearly exhausted. A known resource limit or planned model switch is an immediate checkpoint trigger. When remaining allowance is unknown, use milestone/event-based checkpoints; do not assume telemetry or guaranteed shutdown notice.
3. Before publishing any checkpoint, evaluate the Boolean materiality flow below. A minor nonmaterial edit requires no turnover rewrite, but must have an explicit freshness rationale. At an end-of-session or handoff with changed work, update the turnover even if changes are small. No-op sessions need not manufacture edits.
4. For material changes/partial checkpoints/handoffs, update the single dated current turnover with the previous known checkpoint (if available), branch, confirmed changes, evidence, unresolved risk, next action, and state of unfinished work. Link paths rather than duplicating artifacts. Git history retains earlier versions. Do not invent a future commit SHA or mark untested work passed.
5. Stage only authorized, reviewed files; exclude secrets, caches and unrelated work. Run the [checkpoint procedure](../_tools/CONTEXT.md): record the materiality verdict and fingerprint the staged content; stage the receipt; run the structure and checkpoint gates; commit. Push a complete verified checkpoint early when authorized, then independently verify remote head. A local commit is not proof of remote publication. If unable to publish, record local commit/remaining action and report the limitation. Do not bypass approval or mislabel incomplete work; if a partial state is suitable for a separate authorized workstream branch, label its tests and blockers explicitly.
6. Repeat at the next meaningful milestone instead of accumulating a whole session's work. Preserve independent workstreams without overwriting their state.

## Materiality decision
```mermaid
flowchart TD
 A[Change or checkpoint] --> B{Next required action changed?}
 B -- Yes --> H[Material]
 B -- No --> C{Capability added or removed?}
 C -- Yes --> H
 C -- No --> D{Verification status or evidence changed materially?}
 D -- Yes --> H
 D -- No --> E{Decision dependency or blocker changed?}
 E -- Yes --> H
 E -- No --> F{Stale handoff could mislead next agent?}
 F -- Yes --> H
 F -- No --> G[Nonmaterial]
 H --> I[Update state and turnover]
 G --> J{Handoff or end of session with changes?}
 J -- Yes --> I
 J -- No --> K[Record nonmaterial rationale]
 I --> L[Stage and verify checkpoint]
 K --> L
 L --> M{Semantic freshness and deterministic gate pass?}
 M -- No --> N[Correct or defer affected checkpoint]
 N --> L
 M -- Yes --> O[Commit push if authorized verify remote]
```

## Outputs
[current.md](current.md) and [checkpoint receipt](checkpoint.json); current state and relevant evidence. The receipt is a content fingerprint, not a semantic certificate. Local uncommitted work and sudden forced termination cannot be guaranteed recoverable remotely.

## Check
Cold walkthrough from [START_HERE](../START_HERE.md) can locate next action and distinguish verified from untested. Run the deterministic checkpoint gate after staging and before committing/publishing; a changed staged snapshot or unstaged tracked edit invalidates the receipt. Freshness classification and appropriate publication remain judgment/authorization checks. A failed gate returns to correction within bounded retries, or [autonomous continuation](../_shared/autonomous-continuation.md).
