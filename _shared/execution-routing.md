# When not to use AI
Use the simplest reliable method. Fixed rules belong in deterministic scripts; creative exploration or ambiguous evaluation may benefit from AI. Never delegate required human approvals.

```mermaid
flowchart TD
 A[Define outcome] --> B{Fixed rules can achieve it?}
 B -- Yes --> C{Reliable tool exists?}
 C -- Yes --> D[Use existing tool]
 C -- No --> E[Implement and test smallest deterministic tool]
 B -- No --> F{Inference or judgment useful?}
 F -- Yes --> G[Use bounded AI assistance and evidence]
 F -- No --> H[Human decision or clarify requirement]
 D --> I[Validate outcome]
 E --> I
 G --> I
 H --> I
 I --> J{Pass?}
 J -- No --> A
 J -- Yes --> K[Record result]
```

Examples: file integrity, size limits, IDs, links, Git status, repeatable tests = code. Gameplay concepts, trade-offs, subjective fun exploration = AI and human judgment. Test an inexpensive baseline before adding orchestration, new tools or elaborate context. Inspect outputs, not just exit codes; distinguish no-op, failure, and actual success.
