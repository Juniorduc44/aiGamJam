# Current state

BZ02 · 2027-01-02 · experimental only. [Infected worker](../experiments/blood-zombie/worker.md) runs with `bash play.sh --worker`. Blender GLB, 19 regions, walk in place, chest hit and recovery, F8 snapshot and X11 captures checked. [VR 0.3 build sheet](../quality/asset-build.md) sets trial budgets. Studio lighting updated. Next review shoulder seams and foot contact, then test gameplay camera and crowd performance when authorized. R2 acceptance remains open. Main unchanged.

Status — BZ01d character creator playable on experimental, building on the owner-approved stationary BZ01 preview. Main is independent.
Evidence — Godot 4.8 rig and character tests pass; separate-process restoration of exact record; independently cross-checked SHA-256; four real editor screenshots. 14 base swatches plus custom RGB, complexion, facial/body proportions, hair/eyes/clothing, immutable local saved revisions and stable region IDs. Existing Blood 0.0.30 check/lint and four VM tests passed; native build blocked by absent Clang. Idle data remains explicitly reference labeled.
Next — owner tests visual and saved builds on their PC; then native Blood validation and BZ02 continuous skinned mesh/more organic motion. See [plan](../experiments/blood-zombie/CONTEXT.md) and [record contract](../experiments/blood-zombie/character-records.md).
Run from experimental root: `bash play.sh`. No main merge.
