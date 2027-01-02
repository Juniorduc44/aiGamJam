# Visual realism standard · VR 0.3
[Build sheet, style guide and short checklist](asset-build.md) · [Worker trial](../experiments/blood-zombie/worker.md)

Reusable experimental asset QA for characters, props and environments. This is a visual art standard, not an engineering or functional-accuracy standard. Select a target for the intended camera and use before work begins. Record actual earned tier separately from target; more triangles are not proof of realism.

| Tier | Meaning | Required additional gate | Typical use |
|---|---|---|---|
| R0 | Placeholder | Asset exists and is visible; identity and limitations recorded | Blockout |
| R1 | Recognizable | Silhouette and major visual features read at intended distance; no missing visible major regions | Early gameplay |
| R2 | Crafted realism | Intentional materials with distinguishable finishes; coherent contours, lighting and detail scale; clear at normal inspection distance; documented meaningful visual comparisons | Gameplay / prototype showcase |
| R3 | Close-up realism | Surface transitions, highlights, texture and shape remain convincing across close-up views and two lighting conditions; no distracting seams, clipping, aliasing or obvious proxy features in declared scope | Inspection / hero asset |
| R4 | Photographic realism | R3 plus independent reviewer acceptance against suitable visual references under matched framing and lighting; appearance holds under alternate lighting and angles | High-fidelity cinematic / hero |

R tiers are cumulative. **PASS** means shown by evidence; **FAIL** means an observed deficit; **NOT_TESTED** means evidence missing; **N/A** requires a written justification and cannot waive a defining tier requirement. An untested or failed mandatory gate prevents awarding that tier or higher. Owner can accept an asset below target without changing its achieved rank. Evaluate visual quality, not ability to function as a real object.

R2 also requires the [progressive visual comparison gates](visual-comparison.md). A candidate cannot earn R2 merely because materials or numerical mesh data changed; owner acceptance is a separate recorded verdict.

## Boolean gates
| ID | Tier | Question | Evidence |
|---|---|---|---|
| VR01 | R0 | Is asset visible with declared scope and intended use? | Runtime capture and scope |
| VR02 | R1 | Is the silhouette recognizable from representative views? | Reference and normal-distance images |
| VR03 | R1 | Are the major visible features present and coherent? | Side-by-side review |
| VR04 | R2 | Are distinct surfaces visually legible and materials plausible? | Material and runtime images |
| VR05 | R2 | Are primary contours free of distracting blockout defects at declared normal distance? | At least front/side and oblique views |
| VR06 | R2 | Do detail scale and highlights remain readable at normal distance, without distracting sampling defects? | Captures at normal distance |
| VR07 | R3 | Do close-ups expose no distracting seams, faceting, intersections, noise, clipping or proxy surfaces in declared scope? | Close-up review |
| VR08 | R3 | Does appearance hold across at least two materially different light setups and representative orbit views? | Matched lighting captures |
| VR09 | R4 | Has an independent reviewer accepted reference likeness in matched views and lighting? | Signed/date-stamped review |
| VR10 | R4 | Has the independent review also accepted alternate views and lighting without obvious synthetic artifacts? | Review and evidence |

Separately document runtime budget (triangle count, frame time, memory, LOD and device), provenance and interaction tests. Do not award a production-ready label solely on a visual tier. Record renderer, resolution, camera/framing, lighting, asset version, reference source, assessments, defects, next steps and reviewer. Screenshots must be actual renders, not concept art. Use repeatable capture scripts when practical.

```mermaid
flowchart TD
 A[Declare target and scope] --> B[Capture references and runtime views]
 B --> C{Current tier gates pass?}
 C -- Yes --> D{Target reached?}
 D -- No --> E[Assess next tier]
 E --> C
 D -- Yes --> F[Record verified tier]
 C -- No --> G{Defect or missing evidence?}
 G -- Defect --> H[Refine asset]
 G -- Evidence --> I[Gather evidence]
 H --> J{Iteration practical?}
 I --> J
 J -- Yes --> B
 J -- No --> K[Record highest passed tier and next action]
 F --> L[Separate performance and owner QA]
 K --> L
```

Repeat after material asset changes. Preserve before/after renders and review unresolved defects. If a higher tier is blocked, stop refining that gate and continue independent authorized tasks rather than looping indefinitely. This experimental standard can be refined with more reference assets, subject to review before adoption outside experimental.

Example: [G01.2 frame assessment](../experiments/inspection/realism-assessment.md). Return to [QA routing](CONTEXT.md).
