# G01.3 · R2 visual progress plan
2027-01-02 · experimental only · owner feedback: last two changes do not show a convincing visible difference. R2 is the priority; R3 is deferred. Do not edit other pieces or main. This checkpoint is a plan, not an implemented new mesh or comparison tool.

## Baseline and reassessment
| Version | Evidence | Disposition |
|---|---|---|
| G01.1 | [Prior frame render](views/frame-before.png) | Existing baseline |
| G01.2 | [Side](views/frame.png), [opposite](views/frame-opposite.png), [oblique](views/frame-oblique.png), [close](views/frame-close.png) | Geometry unchanged; finish only; owner sees insufficient perceptible progress |
| G01.3 plan | This plan | No new asset change; R2 is unconfirmed under the improved gates |

[Previous assessment](realism-assessment.md) is retained for traceability. Its preliminary R2 was agent judgment only; it is not accepted against [VR 0.2](../../quality/visual-realism.md) and [VC 0.1](../../quality/visual-comparison.md). Treat as R1 recognized display prop / R2 candidate not yet accepted. Do not claim previous work met the owner's visual standard.

## Execution order
1. Create a versioned reference board from the owner's supplied exterior photo or other authorized photos chosen for visual materials and general appearance. Record the source and the camera limitations. Do not derive mechanical dimensions, scaled outlines or exact working interfaces. Do not use exploded diagrams as engineering plans.
2. Freeze G01.2. Use [capture script](game/record.gd) as a starting point; extend it to lock camera and scene settings, capture selectable named views and save a manifest. Reproduce the earlier G01.1 and G01.2 screenshots as historical evidence when settings match; otherwise explicitly mark historical views noncomparable.
3. Create a deterministic model-to-model overlay/blink and side-by-side reference board, using display-only framing (not physical scale). Validate on an identical render pair to detect false changes, and a known harmless appearance change to demonstrate the comparison works.
4. Identify the largest visually distracting gap at normal distance in the game display: overly planar appearance, uniform surface response, artificial panel boundary or conspicuous proxy details. Choose a single artistic change with a visible success criterion. No mechanical functionality or accurate real-world part dimensions are sought.
5. Render baseline and candidate with locked settings; inspect the side and oblique views, compare to the aesthetic reference board, and record an explicit pass/fail for the named defect. Preserve both iterations even if the candidate is rejected. Repeat only when a meaningful next improvement is available. Do not promote an inconsequential shader adjustment.
6. Publish each demonstrated improvement with comparison evidence in the README and turnover before moving on. Owner review can accept the R2 appearance or identify the next visual gap; R3 remains deferred.

## Blood implementation track
- Current [Blood source](blood/main.blood): reversible display-animation curve and tests. The Godot viewer consumes an offline table; native integration is not established.
- Current geometry: [GDScript model generator](game/model.gd). Current shader: [Godot shader](game/polymer.gdshader). These are not Blood.
- Separately test whether Blood can generate simple original art geometry (e.g. a rounded abstract test shape unrelated to a weapon), deterministic vertex/color data or material parameters that can be imported by Godot. Choose a tiny output contract; check parser/compiler, VM execution and reproducibility against an independent reference; render the imported fixture and compare its visible output. Native integration only after proving the toolchain.
- Do not migrate the working studio or claim Blood-generated geometry before a successful test. If Blood is unsuitable or blocked, record the limitation and use Godot for the visual task while preserving the isolated trial. No change in visual tier based solely on programming language.

## Deliverables per completed iteration
- Versioned actual screenshots, reference source log, before/after overlay, side-by-side appearance board.
- Named visual defect, evidence-backed disposition, actual tier, unresolved gates, test results and next action.
- Updated README and turnover with links. Preserve the same launch command.

The owner can inspect the current candidate via `bash preview-glock.sh`. No new references, reference screenshots, overlays, geometry or Blood geometry test were produced in this planning checkpoint.
