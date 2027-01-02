# Current state

G01.2 · 2027-01-02 · experimental only. [Visual realism standard](../quality/visual-realism.md) and [frame assessment](../experiments/inspection/realism-assessment.md) added. Frame shader only: filtered grain, tactile zone and restrained highlights; geometry and other 41 part definitions unchanged. Preliminary R2, R3 target blocked on close-up defects and missing alternate lighting evidence. Godot tests and 31 X11 animation samples passed; identical endpoints. Owner acceptance and GPU performance remain pending; run `bash preview-glock.sh` and choose Frame.

Status — BZ01d character creator playable on experimental, building on the owner-approved stationary BZ01 preview. Main is independent.
Evidence — Godot 4.8 rig and character tests pass; separate-process restoration of exact record; independently cross-checked SHA-256; four real editor screenshots. 14 base swatches plus custom RGB, complexion, facial/body proportions, hair/eyes/clothing, immutable local saved revisions and stable region IDs. Existing Blood 0.0.30 check/lint and four VM tests passed; native build blocked by absent Clang. Idle data remains explicitly reference labeled.
Next — owner tests visual and saved builds on their PC; then native Blood validation and BZ02 continuous skinned mesh/more organic motion. See [plan](../experiments/blood-zombie/CONTEXT.md) and [record contract](../experiments/blood-zombie/character-records.md).
Run from experimental root: `bash play.sh`. No main merge.
