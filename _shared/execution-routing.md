# Execution routing — when not to use AI
Use the simplest reliable authorized method. Fixed rules belong in deterministic scripts; AI adds value where inference or creativity is required. Reuse before writing code. Treat no as a legitimate route, not a failure of the whole project.

```mermaid
flowchart TD
 A[Define outcome and acceptance] --> B{Fixed rules?}
 B -- Yes --> C{Existing tool usable?}
 C -- Yes --> I[Execute]
 C -- No --> D[Capability discovery]
 D --> E{Suitable existing solution?}
 E -- Yes --> I
 E -- No --> F{Custom tool feasible and worthwhile?}
 F -- Yes --> G[Implement and test smallest tool]
 G --> H{Tests pass?}
 H -- Yes --> I
 H -- No --> J{Bounded retry justified?}
 J -- Yes --> G
 J -- No --> K[Record limitation]
 F -- No --> K
 B -- No --> L{AI useful and authorized?}
 K --> L
 L -- Yes --> I
 L -- No --> M[Clarify or defer affected task]
 I --> N{Outcome verified?}
 N -- Yes --> O[Record result]
 N -- No --> P[Diagnose and bounded retry or defer]
 M --> Q[Continue independent authorized work]
 P --> Q
```

Use [capability discovery](capability-discovery.md) before declaring inability; use [tool verification](tool-verification.md) before adopting an unfamiliar tool. If a task recurs, assess stable rules, frequency, development/maintenance cost and measurable savings before developing a reusable tool. Record it in the [tool registry](../_tools/registry.json) after testing; use existing tools where possible. Do not automate once-off work unnecessarily. Validate actual outputs, not just exit codes; distinguish no-op, failure, and success. Resource and authority limits always apply; follow [autonomous continuation](autonomous-continuation.md).
