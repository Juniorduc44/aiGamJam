# Current state

G01.3 plan · 2027-01-02 · experimental only. Owner feedback: last two frame iterations lack visible progress. [R2 comparison plan](../experiments/inspection/realism-progress-plan.md) and [VR 0.2](../quality/visual-realism.md) require meaningful, locked before/after evidence and reference appearance review. R2 target not accepted; current G01.2 build unchanged. Next: freeze baseline and build comparison evidence, with separate Blood art-data experiment. Run `bash preview-glock.sh`; character lab stays default.

Status — BZ01d character creator playable on experimental, building on the owner-approved stationary BZ01 preview. Main is independent.
Evidence — Godot 4.8 rig and character tests pass; separate-process restoration of exact record; independently cross-checked SHA-256; four real editor screenshots. 14 base swatches plus custom RGB, complexion, facial/body proportions, hair/eyes/clothing, immutable local saved revisions and stable region IDs. Existing Blood 0.0.30 check/lint and four VM tests passed; native build blocked by absent Clang. Idle data remains explicitly reference labeled.
Next — owner tests visual and saved builds on their PC; then native Blood validation and BZ02 continuous skinned mesh/more organic motion. See [plan](../experiments/blood-zombie/CONTEXT.md) and [record contract](../experiments/blood-zombie/character-records.md).
Run from experimental root: `bash play.sh`. No main merge.
