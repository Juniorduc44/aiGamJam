# BZ01d — Character identity and appearance contract

Purpose: one user-created person/infected can be customized, saved, reloaded or duplicated without conflating appearance and identity. The saved artifact is a versioned data record for the existing original 19-region rig, not a mesh export.

## Data and identity

- Schema 1, rig `bz01-segmented-v1`. Canonical appearance: six lowercase six-digit RGB colors (skin, hair, eyes, shirt, pants, boots); hair style and complexion enums; integer percentages for pallor, height, body width, head width, jaw width, nose width and eye spacing. Bounds and allowed values live in [CharacterRecord](game/character_record.gd).
- **Character ID** = SHA-256 of UTF-8 `bz-character-v1:` plus a 32-byte cryptographically random nonce represented in lowercase hex. ID remains stable across edits. New and Duplicate generate a new nonce. The nonce is public record metadata, not a secret.
- **Build hash** = SHA-256 of compact sorted-key JSON containing schema, rig and normalized appearance. Same exact appearance shares a build hash, even with different names/identities. Integer normalization ensures parsed JSON numbers and insertion order do not alter the result.
- **Revision hash** = SHA-256 of compact sorted-key JSON of the entire normalized record except the revision hash itself (includes name, nonce, ID, build hash and appearance). An edit creates a distinct revision. An identical save is idempotent.
- **Region ID** = SHA-256 of UTF-8 `bz-region-v1:<character_id>:<region_key>`, using the stable 19 region names. Every live area has character_id and region_id metadata. Names and appearance edits do not alter region identity; duplicating a character does. No damage/telemetry integration yet.

All hashes are 64 hexadecimal characters. SHA-256 plus random nonce makes accidental identity collisions negligibly likely, not impossible. These are local content integrity checks, not digital signatures, anti-cheat or proof of ownership. A malicious writer with file access can recompute hashes. The schema does not claim to reproduce exact pixels across future rig versions/renderers.

## Local persistence

Records are stored as `user://characters/<character_id>_<revision_hash>.json` (under Godot's application data directory, typically `~/.local/share/godot/app_userdata/Blood Zombie Lab/characters/` on Linux). The in-game Folder button opens the effective location. Running the project from another directory on the same account uses the same Godot user directory. No saves are committed or synchronized.

Save validates the candidate, writes and reads back a uniquely named temporary file, renames it to the immutable revision path, and verifies the published file. Existing valid identical revisions are retained; invalid existing data is refused. The library scans JSON records, independently verifies schema, bounds, enum values, all expected hashes and filename, and excludes invalid records while counting them. The load action re-verifies the file immediately before rebuilding the live character. Older revisions remain loadable, and a saved build is portable as JSON within this schema.

## Appearance transformations

Pallor is separate from base skin color. Neutral, cool ash and olive undertones interpolate toward a luma-derived desaturated shade, preserving deep skin tones rather than interpolating every character toward white. At zero pallor the base color is unchanged. The character height is uniformly scaled; width adjusts mesh positions, limb offsets and region box sizes; head/face adjustments change the original procedural geometry. The region volumes are approximate segment hitboxes, not a precise skin collision mesh.

## Verification / limitations

- [Anatomy and pose checks](game/tests/check.gd), [character schema, hash, UI and rig checks](game/tests/character_check.gd), [separate process persistence check](game/tests/persistence_check.gd). Run `bash play.sh --test` from the root; launcher uses a temporary isolated XDG profile and removes it on exit.
- [Rendered capture script](game/tests/character_capture.gd) requires a graphical display, existing output directory BZ_FRAMES, empty disposable XDG profile, BZ_TEST_PROFILE=1. It exercises save, reload and captures the actual UI; it never needs to use your real character library.
- Human visual acceptance, detailed body rigs, more nuanced skin/texture, mesh/animation import, and authenticated multiplayer identity remain future work. The character editor uses Godot SHA-256; Blood is still the VM-verified idle reference path, not a native runtime dependency.

[Experiment](CONTEXT.md) · [README](../../README.md) · [Editor](game/character_editor.gd) · [Rig](game/lab.gd)
