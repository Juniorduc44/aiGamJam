# Progressive visual comparison · VC 0.1
Companion to [VR 0.2](visual-realism.md). An iteration earns visual credit only when evidence demonstrates a meaningful improvement or verifies a specified defect correction. R2 is the default priority for the inspection experiment: a convincing game asset at normal inspection distance before expanding the close-up target.

## 1. Select evidence and freeze the baseline
- Identify asset, intended distance, target tier, scope, revision, specific visual defect and acceptance criterion before editing.
- Record reference provenance, permission/reuse status, source link or owner-provided source label, date, view, lighting, visible limitations and whether an image is real photography or illustration. Save permitted reference images or link to sources; do not present a diagram, concept or AI-generated visual as a photograph. If suitable views are missing, mark the comparison NOT_TESTED rather than inventing them.
- Freeze the last working revision and capture a reproducible normal-distance side/front and oblique view. Save the exact renderer, resolution, camera, light rig, background and exposure settings. A changed setting is a separate test, not a replacement for the baseline.
- For nonfunctional game equipment, use photography only for broad artistic form, surface, coloration and visual character. Do not use real equipment drawings as engineering geometry, calibrated dimensions, fit or fabrication specifications.

## 2. Build a repeatable comparison set
| Artifact | Purpose |
|---|---|
| Reference board | Permitted photographic examples, source and limitations |
| Baseline capture | Actual last accepted render under locked settings |
| Candidate capture | Actual new render under identical settings |
| Version overlay | Transparency/blink of baseline and candidate renders, with consistent framing; highlights what the edit changed |
| Reference comparison | Side-by-side views with comparable orientation and size on screen; identify broad aesthetic differences without claiming physical measurements |
| Defect ledger | Named visual region, observed deficit, intended correction, before/after evidence, result |
| Progress history | Immutable versioned links to each accepted and rejected iteration rather than overwriting old captures |

For ordinary characters and environments, an optional screen-space contour comparison can use normalized silhouettes, alignment and a difference mask to show visual proportions. Treat perspective and occlusion as limitations and do not mistake pixel differences for world measurements. For the frame experiment, use model-to-model overlays to demonstrate progress and a separate photographic appearance board; no calibrated real weapon outline or mechanical dimension matching.

When practical automate render capture, image identifiers/hashes, version overlay/blink, evidence manifest and the comparison board. Use unchanged input and output settings, check repeatability on identical model revisions, and keep originals unmodified. A numeric difference only indicates change; it is not a quality score. A change in lighting alone never earns a geometry or material milestone.

## 3. Stop and check
| ID | Question | Required evidence |
|---|---|---|
| VC01 | Is the reference suitable for the intended visual use? | Provenance, comparable view, review limitations |
| VC02 | Is there a frozen baseline with locked capture settings? | Version, original PNGs, settings |
| VC03 | Is the visual defect and intended change explicitly named before work? | Defect ledger |
| VC04 | Are before and after captured at comparable settings, with visible version differences? | Actual screenshots and version comparison |
| VC05 | Does the change materially improve the named visual defect at the intended distance, rather than just changing pixels? | Evidence-backed visual review |
| VC06 | Does the appearance remain coherent from another normal-distance angle? | Second camera capture |
| VC07 | Has the owner or another independent reviewer accepted the R2 appearance or explicitly deferred acceptance? | Recorded verdict; a deferral leaves independent acceptance pending |
| VC08 | Are all previous images, negative results and next actions preserved? | Versioned history and turnover |

VC01–VC06 and VC08 are required before an R2 candidate can be accepted internally. VC07 is required for owner-accepted R2. Missing evidence, disagreement or minimal visible progress means the milestone remains incomplete; do not inflate the tier, and do not require the owner to approve every intermediate experiment. Continue independent authorized work while a review is pending.

```mermaid
flowchart TD
 A[Choose visual defect and target] --> B{Reference and baseline adequate?}
 B -- No --> C[Gather evidence]
 C --> B
 B -- Yes --> D[Make one focused change]
 D --> E[Capture locked before and after]
 E --> F{Visible improvement demonstrated?}
 F -- No --> G[Retain or revert candidate]
 G --> H{Another useful approach?}
 H -- Yes --> D
 H -- No --> I[Record blocked gate]
 F -- Yes --> J{Other views pass?}
 J -- No --> D
 J -- Yes --> K[Checkpoint candidate]
 K --> L{R2 gates and owner acceptance pass?}
 L -- No --> M[Record outstanding review or next defect]
 L -- Yes --> N[Accept R2 and preserve evidence]
```

See [frame plan](../experiments/inspection/realism-progress-plan.md) for the first application. Return to [QA routing](CONTEXT.md).
