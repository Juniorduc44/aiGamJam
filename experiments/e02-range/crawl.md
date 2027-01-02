# F02 · Crawl lane

Launch `bash play.sh` and press **5**. Follow the bottom prompt or try the actions in your own order. **T** returns you to the start and keeps the checks. Stay in drill 5 for the same on-screen checklist. F8 saves all recorded attempts in the session.

![Third-person view under the orange crawl gate](crawl.png)

1. Tap **Z** to lie down, **C** to crouch and **Z** to lie down again.
2. Crawl left with **A** for half a second. Turn a little with the mouse beside the divider, then face forward. Crawl right with **D** to return to center and back up briefly with **S**.
3. Switch view with **V** while prone. Crawl forward with **W** until halfway under the orange roof. Release W.
4. Tap **C** and **Z** separately. Both should leave you prone with a blocked message.
5. Crawl straight through until your feet clear the far end and you pass the turquoise stripe. Tap **Z** to stand.
6. Lie down again with **Z**. While moving forward with **W**, tap **T**. Expect a standing reset.
7. Press **F8** at **14/14**, or save a partial ZIP if something looks wrong. Note any visible clipping or awkward movement.

## Test record · 2027-01-02 UTC

Hypothesis — the lower 0.78 m tunnel admits the prone body and prevents both taller poses. Drill 5 uses a rotating 0.86 × 0.54 × 2.06 m movement box and a provisional articulated mannequin pose. Feet and hands, camera comfort and animation need owner review. Crawl speed is 1.45 m/s. C and Z are now available outside the guided clearance lesson.

Codex ran `bash _tools/gpu_lab.sh crawl` on Godot 4.8 NVIDIA OpenGL with the private Glock. The replay registered 14/14 in 13.685 seconds through F8. Both views inspected separately. Headless checks cover wall interference, blocked transitions, open recovery and drill cleanup. F00 and the F01 tap replay passed. The [evaluator](../../analysis/CONTEXT.md) checks pose, recorded travel and action evidence, including missing actions and changed state on blocked requests. Evidence is aggregated across attempts. Full anatomical precision, continuous collision during pose changes and human feel remain open. Owner evidence follows below.

## Owner trial · 2027-01-02 UTC

Report 1, 1,668 events, 253.998 seconds through F8. Archive passed. 12/14 independent actions recorded including the moving reset. Both denied requests at 205.3 and 212.5 seconds targeted crouch. In open space the player rose through crouch at 224.5 and 225.3 seconds. Direct prone-to-standing via Z remains untested under cover and in open space. Retain the twelve results and compare a supplemental ZIP for deny_up and stand separately. Individual export counters remain session-specific. Visual feedback pending.
