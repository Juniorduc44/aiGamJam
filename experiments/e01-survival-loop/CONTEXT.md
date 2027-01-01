# E01 — Dead Signal (working label)
Status: first original playable prototype; iteration / owner fun test pending.
Inputs: [profile](../../project/profile.md), [prior design hypotheses](../prior-mechanics-reference.md), [environment feasibility](../../setup/environment.md).
Hypothesis: a short recover-and-extract loop with rising pursuit pressure, two perspectives and tactical ammo management is enjoyable enough to replay. Essential feedback: recover three cells, clear extraction indicator, time/health failure, quick restart.
Process: open [Godot project](game/project.godot); play the short prototype, switch views, try sprint/dash, reload and route choices. Record whether movement feels responsive, shots read clearly, enemies feel threatening but fair, and the loop creates an urge to replay. Change only one variable per iteration when useful.
Outputs: [arena](game/main.tscn), [player controller](game/scripts/player.gd), [chaser](game/scripts/chaser.gd), [arena loop](game/scripts/arena.gd), [smoke tests](game/tests/smoke.gd), [Windows preset](game/export_presets.cfg), [playtest notes](playtest.md).
Check: from repository root, run `bash play.sh --test`; from game dir, the same command works. A passing script proves scoped behavior; not visuals, fun, Windows export or release eligibility. Full design requires 15+ minutes per competition; this 150-second experiment deliberately is not submission-ready.

Launch: [portable launcher](game/play.sh), [player instructions](game/README.md). From repository root or extracted game ZIP root run `bash play.sh --extraction`. Package from a committed snapshot with `git archive --format=zip -o DeadSignal_Godot_E01.zip HEAD:experiments/e01-survival-loop/game` (output outside repository recommended). The ZIP is a Linux source playtest, not a submission build.

[First iteration screenshots and reproduction](playtest.md#first-graphical-runs--2027-01-02) · [Player overview](../../README.md)
