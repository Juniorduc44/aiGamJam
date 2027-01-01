# Stop and check does not mean stop working
Use existing authority before asking. Tool permissions are not decision authority. Never bypass explicit owner, eligibility, legal, safety, or cost gates.
- Level 0: predefined rule resolves decision. Execute.
- Level 1: judgment within granted scope. Decide, record consequential rationale.
- Level 2: authorized, safely reversible provisional choice. Record assumption, risk, rollback, validation and review need. Continue.
- Level 3: unresolved owner judgment that can be deferred. Queue it; continue independent authorized work.
- Level 4: blocking prerequisite or approval. Block only dependent task; queue decision. Continue independent authorized work.
If no productive independent authorized task remains, persist state and await input; respect runtime/resource limits. Do not fabricate work or approval. After a failed checkpoint, isolate failure, test a changed approach within budget, then queue if blocked.
Use [workstream contract](../_tools/CONTEXT.md) for persistent state and [turnover](../turnover/CONTEXT.md) for handoff. Re-evaluate deferred decisions on owner response.

```mermaid
flowchart TD
 A[Decision] --> B{Existing authority resolves?}
 B -- Yes --> C[Decide and continue]
 B -- No --> D{Safe reversible authorized choice?}
 D -- Yes --> E[Provisional choice and record]
 D -- No --> F{Can defer?}
 F -- Yes --> G[Queue for review]
 F -- No --> H[Block dependent task]
 G --> I{Independent authorized work?}
 H --> I
 I -- Yes --> J[Continue independent work]
 I -- No --> K[Persist state and wait]
```

Parallel tracks: research and game work may run independently (separate sessions or worktrees when available). Identify one owner per writable scope, stable read-only references, base commit, inputs/outputs, dependencies, acceptance checks and merge reviewer. Re-read baseline before integration; do not overwrite concurrent work. Shared QA changes need owner approval; research intake does not preempt independent game work. No paid API batching required.

At milestones or known interruption risk, persist state immediately and follow [turnover freshness](../turnover/CONTEXT.md); no assumption of available credit telemetry or guaranteed final turn. Continue from the last confirmed remote checkpoint if the previous session stopped abruptly.
