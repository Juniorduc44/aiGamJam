# Compact prop · presentation plan

[Foundation review](e02-range/foundation.md) · [Private asset rules](../competition/asset-registry.md) · [F8 review](../analysis/CONTEXT.md)

**Question.** Can a player line up the sights and distinguish a shot, a rejected press, an empty pistol and a completed reload by motion and sound? Keep the simulation, aim traces and copy accounting common to both visuals. Human preference remains open.

```mermaid
flowchart TD
 A[Inspect owner source and exported nodes] --> B{Named assemblies available?}
 B -- Yes --> C[Bind each part and verify sight alignment]
 B -- No --> D[Use trainer or static preview and report missing motion]
 C --> E[Play committed shot and reload states]
 D --> E
 E --> F[Compare sound events with the action log]
 F --> G[Replay both views and all stances on the course]
 G --> H{Any mismatch?}
 H -- Yes --> I[Isolate input, state, transform or audio] --> E
 H -- No --> J[Owner checks feel, sight readability and mix]
```

[Track actions across sessions](../analysis/player-progress.md) · G06 remains a player judgment.

## G00 · Source inspection, 2027-01-02

Local inputs in experiments are compact-prop_38.blend and compact-prop_38.glb. The GLB matches the pinned private preview byte for byte. Keep both out of source control and distribution. Blender 5.3.1 with auto-execution disabled found 98 mesh objects, 11 empties, seven text objects and one 120-frame controls action. The slide and trigger each have one driver, the magazine has three. There are no sound clips or armature. The exported GLB has 112 nodes, 101 meshes, 14 materials and zero animation clips. Godot displays 96 meshes after filtering authoring helpers. The frame, grip, magazine and slide are sibling assemblies. The trigger and slide stop belong to the frame. The sights and front detail belong to the upper. This is a modular visual prop with no independent internal simulation or hand rig.

**Baseline 2f424e3.** The wildcard chose Slide stop assembly. The actual Slide assembly stayed put. RMB only narrowed the field of view. No magazine travel or imported sound. Use the authored control ranges in model coordinates. Bind by exact name. Preserve source bytes.

| Trial | Positive and contrasting cases | Acceptance |
|---|---|---|
| G01 Aim | Hold RMB at rest, release, V, repeat low and prone | First-person front mark within three pixels of centre at 1280×720 after settling. Third person maintains the shoulder reticle. No ammo or hit changes from aiming alone. |
| G02 Cycle | Shoot, hold, reject, shoot last round and click empty | Upper travels and returns once on a live round. Stop stays fixed. Last round locks open. Empty press produces dry feedback only. |
| G03 Reload | R during lock, F during travel, retry and T | Magazine leaves and returns. No transfer on interruption. Empty lock clears on completed load. Copy ownership and counts survive. |
| G04 Sound | Compare generated shot, movement, dry press, magazine and closure against F8 | One shot sound per shot, no AI shot on dry or mechanical sounds. Verify generated sample amplitude and timing separately from listening. |
| G05 Views | Compare no asset and compact file in first and third person at three heights | Grip anchor follows the animated hand. No stuck parts after V, F, T or Esc. Compare captured sight, lock and reload frames. |
| G06 Review | Replay circuit with both shot choices, then owner listens and aims | Matched outcomes and no new errors. Owner decides on zoom, weight, aim speed and audio balance before further polish. |

## First iteration · 2027-01-02

[Presentation](e01-survival-loop/game/range/presentation.gd) · [Playback](e01-survival-loop/game/scripts/shot_audio.gd) · [Checks](e01-survival-loop/game/range/prop_test.gd)

**G01–05 automated subset.** Working tree from 2f424e3. Hold RMB for a 0.17 s transition to aligned sights. V switches to shoulder aim. Live shots drive kick, flash and the named upper. Check the final open lock, press again to hear a dry click, then try R and swap with F halfway. Return with F, reload and compare with a partial reload. An interrupted transfer leaves rounds unchanged. The magazine path, trigger pivot and slide translation use the source control ranges. Audio is synthesized locally unless a private override is supplied. A delayed mechanical cue follows a committed round. The magazine seating cue precedes transfer. Only a committed shot generates a shot hearing event.

With the compact GLB, `bash _tools/gpu_lab.sh prop` passed 114 checks on the NVIDIA display, including image saves. One report reconciled twelve live rounds, twelve cooldown refusals, one dry press, reload interruption, transfer and an incoming strike. Reviewed first-person sight, hip, reload, shoulder, prone, guide and warning frames. Raised and turned the reload to expose the magazine, cleared the settled sight of the plus reticle and adjusted shoulder visibility. The trainer passed 78 headless checks. Seven generated clips have nonzero, unclipped individual samples. The dummy audio driver cannot verify the mix on speakers.

**G06 REVIEW.** Use `bash play.sh` from root. The pinned compact file is preferred when present. Explicit GLOCK_GLB still overrides it. The glove and character remain proxy shapes. Third-person motion is small from behind. No rigged off-hand, individual casing simulation or recorded prop audio. Decide whether sight speed, grip and sound need another pass after playing. Revert the presentation changes together with the matching tests to compare against 2f424e3 in a separate checkout. Original binaries are unchanged.

**Follow-up.** The settled sight test now fires the first shot aimed and verifies the chest contact. Headless trainer 79 and compact prop 97 checks passed. An independent X11 run with the actual mouse button bindings confirmed one aimed shot and one interrupted reload in F8. The corrected circuit wrapper matched 18 prop trials across the three caps. See the [field sheet](e02-range/foundation.md) for the extraction regression and its correction.

## Final check · fb1593c plus expanded tests

The new [six-combination sequence](e01-survival-loop/game/range/foundation_test.gd) covers standing, crouched and prone in both views through firing, empty lock, dry press, reload, pause, cancellation, swap back, transfer and settled assembly transforms. Both trainer and compact passed. The graphical prop test passed 115 checks. The [final circuit](e02-range/foundation.md#final-f15-repeat) matched across all 18 trials.

Run `bash _tools/gpu_lab.sh mix` for the [game output probe](e01-survival-loop/game/range/mix_test.gd). With generated audio, the live shot and associated effects peaked at 0.384 of digital full scale. Six isolated feedback cues peaked between 0.117 and 0.173. All seven windows contained signal, with no captured clipping or discarded frames. The test reads the game output bus and uses the dummy driver. It does not measure room sound, headphones, perceived loudness or all possible simultaneous sounds. The owner should judge these while playing.
