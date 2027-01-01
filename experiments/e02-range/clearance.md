# F01 · Crouch and clearance

Run `bash play.sh` and press **4**. Stay facing forward. Follow the bottom prompt and release the movement key when it changes. Use **4** to start a fresh attempt. Use **T** only when prompted. Crouch is limited to this drill.

![The orange low entrance and the teal high gate beyond it](clearance.png)

## Your checklist

1. **W** until the orange tunnel stops you. **S** back until prompted to crouch.
2. Hold **C** for one second, release it, then **W** until the guide stops you under the roof.
3. Tap **C** once. Look for **Stand blocked**. Press **V** under the roof.
4. **S** back out until prompted. Tap **C** to stand, then **C** to crouch. Press **T**. You should reset standing in third person.
5. **W** into the orange entrance again. Tap **C**. Press **Esc** to pause and **Esc** to resume.
6. **W** until stopped under the roof. Double-tap **C** within 0.6 seconds. Both rises should be blocked.
7. **W** through the far end until stopped. Tap **C** to stand. **W** through the teal gate.
8. At **19/19**, press **F8** once. Leave the ZIP in logs/. F9 opens the folder. If anything goes wrong, export before restarting so the partial attempt survives.

Tell us if the camera entered the ceiling, a view felt obstructed or a prompt was confusing. The log cannot establish what you saw.

## Evidence and follow-up

2027-01-01 UTC · E02.03 range with F01 · Codex · owner review pending. Hypothesis and acceptance cases in the [test card](../foundation-testing.md#first-iteration-card--f01). The 1.75 m standing capsule and 1.40 m crouching capsule face openings of 1.50 and 2.55 m. The enlarged rise probe reaches 1.91 m to protect the head. Crouch lowers the first-person pivot from 1.53 to 0.96 m and shot origin from 1.43 to 0.86 m. The guide brakes forward motion at measurement points. Unassisted traversal and combat postures remain separate experiments.

Run `bash _tools/gpu_lab.sh clearance` for a graphical replay. The NVIDIA run exported 228 events over 16.425 s and completed 19/19. Inspected both camera views separately. F00 replay, 71 range checks with model, 23 extraction, six launcher and 30 workspace tests passed. The 1.90 m and 1.93 m headroom controls denied and allowed rising respectively. A partial attempt reported its next missing step. A changed-ammo rejection fixture failed as expected. Both prior owner logs still evaluated.

Follow [log evaluation](../../analysis/CONTEXT.md) on the new ZIP. Check the latest attempt's F01_steps separately from archive integrity. A partial sequence needs a retry from the first missed instruction. If the player reports a mismatch, reproduce that step before advancing to F02.
