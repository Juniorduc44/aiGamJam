# Browser Edition · 2027-01-02 · Design handoff

**Branch** · `browser-edition` from `skeleton` at `ad08b88348fce9145ca38fa77d0dcf321244204bed5ea05f97c01f33c8ba80ca`. Previous verified remote checkpoint `f6bf1eb84e92db9992025f67a4c5aa97a9f4fa33a836a4545e3c624f9bd8d854`.

**Resume** · Read the [current state](../project/current-state.md) and [walkthrough](../project/walkthrough.md). Start with “Imagine the best ten seconds of a run. What does the player actually do?” The owner wants discussion before implementation. No model change is required. Keep the current branch.

**Prepared** · [Machine and export assessment](../setup/environment.md), [timing targets](../setup/browser-target.json), [measurement procedure](../setup/browser-quality.md), [local analyzer](../_tools/browser_report.py) and [private deployment steps](../release/browser-demo.md). GitHub tracks source. The assistant will use ChatGPT Sites for future playable links. No automatic GitHub deployment was configured.

**Evidence** · The initial 102-file tree matched the source branch. The 23 inherited unit tests and six new [synthetic timing tests](../_tools/test_browser_report.py) passed in the development shell. CLI fixtures returned the four documented statuses. Run the [checkpoint procedure](../_tools/CONTEXT.md) after changes.

**Open** · Gameplay, engine and export feasibility, browser graphics and sound, laptop measurements, human playtest and hosted verification. The cloud browser lacked WebGL 2 on the reference page. There is no demo or Site URL yet. Verify the actual browser GPU and collect fresh data before treating any proposed target as achieved.
