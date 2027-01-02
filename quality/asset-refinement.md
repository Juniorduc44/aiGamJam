# Asset refinement

Use this contract for original or authorized 2D and 3D assets, from first candidate through revision and runtime delivery. Create one [iteration record](../_templates/asset-iteration.md) and resume from its last accepted revision. The [U20 checks](register/u20.md) and the project's rights, quality and publishing rules still apply. [R009](../research/sources/R009.md) records the consolidation with [R008](../research/sources/R008.md).

```mermaid
flowchart TD
    A[Asset task] --> B{Accepted baseline exists?}
    B -->|Yes| C[Record accepted revision and edit a working copy]
    B -->|No| D[Define target for first candidate]
    C --> E[Declare scope, protected features and evidence]
    D --> E
    E --> F[Build candidate and compare]
    F --> G{Target and protected checks pass?}
    G -->|Fail| H[Diagnose and revise candidate]
    H --> F
    G -->|Evidence missing| I[Record open checks and resume point]
    G -->|Pass| J[Reopen master and verify delivery]
    J --> K{Delivery result}
    K -->|Fail| H
    K -->|Evidence missing| I
    K -->|Pass| L[Review and record decision]
    L -->|Accepted| M[Advance exact accepted revision and checkpoint]
    L -->|Changes needed| E
    L -->|Pending| I
```

## Operating procedure

1. **Establish the starting point.** Record the accepted revision, identity of its inputs and exports, protected components and rollback path. Edit a working copy. A first version is a candidate with no previous baseline. Record permitted reference, modification and distribution uses. Keep restricted material and machine-specific paths out of published evidence.
2. **Declare a focused change.** Define the intended improvement, observable acceptance criteria, relevant tolerances and why, protected behavior and applicable runtime budgets. Record units, axes, landmarks and intended views. Use ratios or image-space criteria for uncalibrated references. A perspective image alone cannot establish physical dimensions.
3. **Build and compare.** Preserve identifiers, transforms, pivots, rig links, materials and other protected properties as applicable. Keep editable sources, exports and evidence identifiable. Use matched camera, framing, pose, lighting, resolution and color settings. For silhouette work, compare registered target, previous, candidate and difference views where available. Check protected regions separately. If measuring overlap, record missing and excess area as well as intersection over union. Empty or misaligned masks invalidate the comparison. For a numeric target, signed error is candidate minus target, and improvement is the decrease in absolute error. Apply the tolerance and protected checks independently. A target improvement cannot clear a protected failure.
4. **Verify appearance and delivery.** Inspect intended views and scale, including closest gameplay framing where applicable. For 3D, examine outlines, joints, seams, shading and motion in assembly as applicable. For 2D, inspect legibility, dimensions, alpha and frame order at native and intended display sizes. Reopen the master in a fresh process. Reopen or cleanly reimport the final delivery. Check representative use in the target runtime when applicable. Record versions, reproducible commands, fresh results and final file identities. A hash identifies bytes. A process exit does not establish appearance or correct runtime behavior.
5. **Review and resume.** Ask for an independent review when authorized and available, or record a self-review. Use project acceptance authority and identify the exact revision and accepted components. Advance the baseline only after required checks pass and acceptance is recorded. On failure retain the accepted revision. Use NOT_TESTED for missing evidence and BLOCKED for the iteration when a prerequisite prevents progress. Record the next test and rollback target and follow [turnover](../turnover/CONTEXT.md). A headless audit can cover structure and measurements while visual or human acceptance stays open.

## Blender route for rigid props

1. Start with the game mesh and check proportions and the outline in the intended camera. Keep visible silhouette features and independent moving parts in geometry. Preserve their pivots and use separate collision geometry when applicable.
2. Keep a separate editable source for the bake. Use clean quads where edge loops help edit curved surfaces or control subdivision. Inspect evaluated shading and the runtime triangulation. Favor the topology that serves the mesh and the intended views.
3. Try a native selective bevel and subdivision first. If a visible defect justifies more processing, compare a per-part remesh, smoothing or decimation pass. Keep thin features, clearances and openings intact and use asset-appropriate scale and settings. No universal modifier preset or mandatory add-on.
4. Bake tangent-space normals onto the UV-unwrapped game mesh. Compare under matched, readable lighting, including grazing light. Check seams, corner shading and unintended projection between parts. Verify the imported normals, material and geometry at intended viewing distances. Check bloom separately when the in-game presentation uses it. Keep the simplest version that passes the visual, functional and budget checks.

## Acceptance exercises

| Exercise | Expected result |
|---|---|
| New agent receives a prop refinement task | START_HERE leads through the asset route to this contract and the record. Unrelated gameplay follows its own route. |
| First sprite | Record a candidate and required views. Previous revision is unavailable. |
| Lid error falls from 6 px to 1 px within tolerance, but a locked emblem moves 3 px | Fail the protected check. The accepted revision stays available. |
| Export drops a required texture | Delivery fails even if the editable master looks correct. |
| Renderer unavailable | Preserve structural findings and the missing render step. Visual acceptance remains open. |
| Accepted revision | Advance the recorded revision and only its accepted components. |
| Repeated intake | Resolve the identical source through its recorded fingerprint. |
