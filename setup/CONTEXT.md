# Setup — assess actual environment
When targeting browsers, run the [clean export and device checks](../quality/browser-games.md) before choosing a runtime.
## Inputs
- Reference: `../project/profile.md`
- Reference: `../_shared/execution-routing.md`
## Process
1. Inspect OS, shell, CPU/GPU, RAM, disk, installed engines and supported export targets. Do not infer from previous host.
2. Identify available AI harness, actual filesystem access, CLI/headless capability, and GUI/VNC fallback only if needed.
3. Evaluate engine candidates for gameplay iteration, license, cost, size, target export, and clean-machine testing. Do not install or purchase without appropriate authorization.
4. Record prerequisites, alternatives, commands and limitations in environment.md; run a minimal export spike before recommending engine selection.
## Outputs
- environment.md (create from observations, not guesses)
## Check
Human reviews evidence that the chosen toolchain can build and test the required target. If not tested or infeasible, return to assessment.

For Browser Edition, read the [environment assessment](environment.md) and [quality procedure](browser-quality.md).
