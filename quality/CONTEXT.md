# QA integrity assessment
For a browser game use the [browser workflow](browser-games.md) and [repair guide](browser-fixes.md).
For an asset acceptance review, use [asset refinement](asset-refinement.md) and its [iteration record](../_templates/asset-iteration.md).

## Inputs
- Reference: `register/CONTEXT.md`
- Reference: `../_templates/assessment.json`
- Working: `assessment.json`
## Process
1. Choose the question by its category in the register; load one category at a time.
2. Decide applicability from actual workspace requirements and document rationale for N/A.
3. Inspect evidence. Use deterministic tools whenever possible; never mark PASS merely because instructions exist when the question requires runtime verification.
4. Record status, evidence, date, reviewer, remediation and retest. FAIL routes to correction then retest; NOT_TESTED routes to evidence gathering.
5. Repeat until the applicable release-critical checks are satisfactory or an explicit owner-approved exception exists. Do not spin indefinitely; stop and escalate blocked/repeated failures.
## Outputs
assessment.json (create from template, unrecorded questions are NOT_TESTED)
## Check
Run `python3 _tools/workspace_check.py`; separately review truth and adequacy of evidence. The checker validates records, not actual outcomes.

For relationship assessments follow [workspace continuity](../_shared/workspace-continuity.md); structural evidence is not semantic QA.

## Asset visual-quality assessment
For realistic visual assets, follow the [visual realism standard](visual-realism.md). This experimental rubric records the earned tier, evidence and unresolved visual and performance gates separately from workspace integrity.

For progressive asset iterations, use [visual comparison](visual-comparison.md), with locked captures and visible before/after evidence.

For asset creation use the [build sheet and short checklist](asset-build.md).
