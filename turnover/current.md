# Experimental turnover 002
Date — 2027-01-02. Branch experimental. Base is remote skeleton 3622d5e23c65f0eb2c65b60b7c7a53e24c8dd03753371b0b2c7aac4195d1f0ec.
Prior published checkpoint: 719ec00080a328aeaf1cf61075e7512e9ddcd2dc56687c4e4965b235d10e0a4f.

Read [START_HERE](../START_HERE.md). [Plan](../experiments/blood-zombie/CONTEXT.md) · [state](../project/current-state.md) · [README](../README.md).

Completed — Godot 4.8 observation range and 19-region original segmented rig; 120-frame looping idle; orbit, zoom, pause and anatomical overlay; three actual rendered screenshots; root launcher. Blood 0.0.30 installed in isolated temporary home; typecheck, lint and four VM tests including exact fixture rows passed. Godot checks passed anatomy, schema, loop, motion, fixed feet and invalid data rejection.
Blocker — native Blood tests and build fail for missing Clang 16+. Reference fixture is VM-verified, not native generated. No gameplay or visual acceptance by owner yet. Use `bash rebuild-blood.sh --vm` for repeat verification and `bash rebuild-blood.sh` after native dependencies are available. Do not install into main's environment or merge to main.
Next — owner runs `bash play.sh`, evaluates silhouette and movement; autonomous follow-on is isolated native toolchain verification; BZ02 continuous original mesh when ready.
