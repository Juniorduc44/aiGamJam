# Research R002 and autonomy — approved integration package
Date: 2027-01-02.
Status: autonomy principle, autonomous decision flow, graph integrity workflow, and six graph QA questions approved in conversation; full baseline integration and promotion approved by owner on 2027-01-02.
Source assessment: [R002](sources/R002.md). The autonomy extension is a user-driven operational refinement, not a claim extracted from Jake's video.

## Approved principle
Stop and Check must not mean Stop Working. If a task encounters a decision beyond its authorized scope, choose a safe authorized provisional path when possible, defer the decision when appropriate, or block only the work dependent on it. Continue independent authorized tasks while the owner is unavailable; persist state and wait only when no authorized productive work can proceed or an execution/resource limit is reached. Tool permissions do not extend decision authority. Do not evade required approvals, fabricate test results, introduce unapproved costs, or invent work to stay busy.

## Approved decision flow
```mermaid
flowchart TD
 A[AI encounters a decision] --> B{Existing rules or authority resolve it?}
 B -- Yes --> C[Decide and continue]
 B -- No --> D{Safe authorized reversible decision?}
 D -- Yes --> E[Make provisional decision and document it]
 D -- No --> F{Can decision be deferred?}
 F -- Yes --> G[Add to human review queue]
 F -- No --> H[Block affected task]
 H --> I{Independent authorized work available?}
 G --> I
 I -- Yes --> J[Continue independent work]
 I -- No --> K[Persist state and await input]
 C --> L[Continue workflow]
 E --> L
 J --> L
```

Authority levels: 0 predefined; 1 autonomous within granted authority; 2 provisional reversible authorized choice with recorded rationale; 3 deferred owner review; 4 blocking dependency. Level 4 stops affected work, not unrelated work. Explicit owner/safety/legal/financial/eligibility gates cannot be bypassed by a provisional decision. Record the affected task, decision, alternatives, consequence, current status and any dependency; re-evaluate when approval arrives.

## Approved graph integrity workflow
Owner approved generating a relationship graph after workspace creation or modification, checking required references and required document reachability, reviewing unnecessary coupling, correcting failures and retesting before recording the structural integrity result. This is a structural gate, not a semantic QA or gameplay certification. Follow autonomous decision routing for persistent or blocked failures rather than looping forever.

The graph must distinguish actual navigation edges from physical containment; the owner requested a START_HERE.md-centered view that exposes direct and transitive routes and represents every tracked file and folder, including infrastructure such as .gitignore. Current-state reachability gaps must be reported rather than silently connected. An inventory route is now approved as a discoverability requirement via the six questions below; its concrete implementation is pending integration. Not every tracked artifact needs to be read on startup.

## Approved graph QA questions
Owner explicitly approved all six questions on 2027-01-02. Each is a positive Boolean test with expected answer Yes. These are owner-driven refinements; consolidate with existing QA IDs where equivalent, rather than duplicating them.

| Question | Candidate verification evidence |
|---|---|
| Is there a clearly designated workspace entry point? | Inspect the designated entry and supported agent startup adapters. |
| Can all tracked files and folders be discovered from that entry point through an inventory route? | Compare recursive tracked inventory and derived folders against reachable inventory nodes, with no omitted tracked paths. |
| Are physical relationships distinguished from navigational relationships? | Verify typed edges and actual origin of references separately from containment. |
| Can task-specific information be reached without loading unrelated material? | Trace representative task routes; inspect the required reading set and validate it against the task contract. |
| Can undocumented or unreachable files be identified automatically? | Test against synthetic missing routes, broken references, isolated files, and intentional inventory-only items. |
| Does the graph accurately reflect the current repository? | Regenerate against the current Git snapshot and working tree; independently check node and edge evidence and reject stale snapshots. |

Owner rationale: treat workspace connectivity like tracing a shipboard communications circuit (fox-and-hound). Establish a distinct starting point, trace the meaningful route to its intended termination, locate interruptions or incorrect connections, and verify end-to-end function. Physical proximity does not prove functional or semantic correlation. A successful path traversal alone does not prove that the target fulfills the task; review the content/contract as appropriate. Preserve least-context task execution separately from comprehensive inventory discoverability.

## Approved integration package
- Six new R002 QA checks and seven refinements in the [source assessment](sources/R002.md), with U19-04 superseded by the wording below.
- Record eight corroborating findings as source references, not duplicate requirements.
- Parallel workstream routing: prefer independent AI sessions and Git worktrees; isolate writable paths, checkpoints and merges. Research must not interrupt independent game development. No paid API batching required.
- Consolidate six parallel-workflow candidates and six autonomous-continuation candidates into existing U11, U19, U17 and related categories; add only distinct tests.
- Revised R001-U19-04: Are decisions exceeding the agent's authorized judgment identified, classified and routed to an appropriate resolution path without unnecessarily interrupting independent work? Applies to single-agent and multi-agent workflows.
- Implement a lightweight per-workstream review queue and stage state; verify a safe synthetic scenario with a deferred decision, blocked task and independent work, plus no-work-left state. Human review is limited to decisions that truly require it.
- Keep raw transcripts private by default; preserve source attribution; maintain owner approval for changes to the shared QA baseline.
- Run structure, source-index and relevant deterministic regression checks; distinguish tested routing from untested actual cross-model operation.
- If approved, integrate in skeleton, promote to main, preserve initial checkpoint and upstream snapshot, and verify remote changes. Local integration and remote promotion are verified separately; do not claim a push until confirmed.

## Final gate
Owner approved all prior refinements, including recurring-task automation, feasibility/fallback, capability discovery, structured research (advanced operators), evidence-based tool assessment and proportional optional Docker isolation. No new paid access or system-wide installation authorized. Implement in existing categories, retain evidence and limitations, test and promote generic changes to skeleton and main; preserve initial checkpoint and upstream snapshot.
