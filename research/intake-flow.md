# Research intake — decision flow
For the executable human/agent procedure, see [research contract](CONTEXT.md).

```mermaid
flowchart TD
 A[User provides material] --> B{Workspace research intent?}
 B -- Explicit other task --> C[Route to requested task]
 B -- Ambiguous --> D[Clarify intent once]
 D --> B
 B -- Yes --> E{Source accessible?}
 E -- No --> F[Request text or permission]
 F --> E
 E -- Yes --> G[Capture provenance and fingerprint]
 G --> H{Exact fingerprint already registered?}
 H -- Yes --> I[Report existing ID; reassess only on request]
 H -- No or unavailable --> J{Same video or potential revision?}
 J -- Yes --> K[Compare and resolve source identity]
 K --> L[Register or resume source ID]
 J -- No --> L
 L --> M[Chunk, identify topics and methods]
 M --> N[Derive atomic Boolean questions]
 N --> O[Compare relevant master QA categories]
 O --> P{Candidate disposition}
 P -- New --> Q[Propose new ID and verification]
 P -- Reinforce or refine --> R[Link to existing ID]
 P -- Contradict --> S[Record conflict and evidence]
 P -- Redundant or reject --> T[Record rationale; no addition]
 Q --> U[Present structured assessment]
 R --> U
 S --> U
 T --> U
 U --> V{Owner approves baseline edits?}
 V -- No --> W[Retain proposal only]
 V -- Yes --> X[Apply scoped edits and log]
 X --> Y{Checks pass?}
 Y -- No --> X
 Y -- Yes --> Z[Record approved update]
```

The exact hash gate is deterministic; semantic overlap, source interpretation and quality judgments are AI/human work. No automatic publication or baseline change is implied.
