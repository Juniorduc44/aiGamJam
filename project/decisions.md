# Browser Edition decisions

| ID · 2027-01-02 | Decision and basis | Status and next review |
|---|---|---|
| B01 | Branch from the verified `skeleton` revision. Scope is a high-quality browser game for the owner's Linux laptop. | Owner direction. Keep game-specific work isolated here. |
| B02 | Discuss gameplay before building. The three reference games inform the conversation. | Owner direction. Resume the [walkthrough](walkthrough.md) at question 1. |
| B03 | Use 1440p at 60 fps as an initial measurement target so changes have a repeatable comparison. | Proposed. Revisit after checking the actual display, renderer, frame timings and owner priorities. |
| B04 | Evaluate a small WebGL 2 control and Three.js before committing to an engine. | Proposed. Compare [exports](../setup/environment.md) after scope is agreed. Replace either candidate if unsuitable. |
| B05 | Keep the existing browser-edition name and use GitHub for source checkpoints. Deploy a finished demo directly through [ChatGPT Sites](../release/browser-demo.md). | Owner delegated naming and requested direct hosting for future demos. Default to a private audience. No publication performed. |
| B06 | Owner supplied three successive prompts. This supersedes B02 and B04 for [EXTRACTION](../experiments/extraction/README.md). | Preserve the first playable capture and test the static Three.js export. Keep the guided walkthrough for a later comparison. |
