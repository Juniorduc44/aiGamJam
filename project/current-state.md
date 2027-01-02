# Current state

**Trial 01 · 2027-01-02 · experimental only.** [Frame results](../experiments/inspection/trial-01.md) and [rebuild SOP](../experiments/inspection/frame-sop.md). Clean source replay matched the 19,000-triangle GLB and all eight PNGs. Godot checks, live selection, F8 and reassembly passed. Next is owner review of Frame via `bash preview-glock.sh`. R2 remains open. No matched lower-effort comparison or credit telemetry. Leave other pieces, main and skeleton unchanged.

Status — BZ01d character creator playable on experimental, building on the owner-approved stationary BZ01 preview. Main is independent.
Evidence — Godot 4.8 rig and character tests pass; separate-process restoration of exact record; independently cross-checked SHA-256; four real editor screenshots. 14 base swatches plus custom RGB, complexion, facial/body proportions, hair/eyes/clothing, immutable local saved revisions and stable region IDs. Existing Blood 0.0.30 check/lint and four VM tests passed; native build blocked by absent Clang. Idle data remains explicitly reference labeled.
Next — owner tests visual and saved builds on their PC; then native Blood validation and BZ02 continuous skinned mesh/more organic motion. See [plan](../experiments/blood-zombie/CONTEXT.md) and [record contract](../experiments/blood-zombie/character-records.md).
Run from experimental root: `bash play.sh`. No main merge.
