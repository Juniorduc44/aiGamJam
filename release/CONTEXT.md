# Release — export, verify, package
For a browser target, review the [run evidence and status](../quality/browser-games.md) for each supported path before a release decision.
## Inputs
- Working: `../project/profile.md`
- Working: `../project/current-state.md`
## Process
Define release target, test clean target environment, validate packaging and capture evidence. Use deterministic tooling for sizes and hashes where required. Do not publish until the owner approves.
## Outputs
Build and verification report, and release metadata.
## Check
Human verifies launch, playability, target constraints, and readiness; failures return to relevant stage.

For this project, additionally follow [competition submission checks](../competition/submission-checklist.md).
