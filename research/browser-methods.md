# Browser game methods · reusable decisions

Owner requested selective promotion on 2 January 2027. These are engineering notes for the [browser workflow](../quality/browser-games.md). The template uses original examples and contains no book pages, game assets, account details or private device profiles. No paid login is required to run the checks. The existing QA identifiers remain unchanged.

| Reference and scope | Reusable decision | Verification |
|---|---|---|
| Robert Nystrom, [Game Programming Patterns](https://gameprogrammingpatterns.com/contents.html), Game Loop, State and Spatial Partition | Represent pause, running and transition states explicitly. Distinguish render callbacks from simulation steps. Use a grid only when it preserves interactions across cells. | Freeze at a known pose. Compare exhaustive and indexed contacts before and after a cell crossing. |
| Steve Rabin, editor, [Game AI Pro](https://www.gameaipro.com/), first volume, chapters 23–24 | Share goal information for crowds. Account for body clearance. Close range alone does not establish that two actors can touch. | Test both sides of a thin obstacle, narrow paths, a moving target and density growth. |
| Jos Dirksen, [Learn Three.js, fourth edition](https://learning.oreilly.com/library/view/learn-three-js/9781803233871/), chapters 3–4 and 10 | Match the material to the intended lighting model. Separate surface colour, fine relief, roughness and reflected imagery. | Compare identical frames under moving light and at grazing angles. Check labels separately from physical surfaces. |
| Same book, chapters 7, 9, 11 and 12 | Batch repeated effects, sample joint animation from the simulation, order render passes deliberately and place audio relative to the listener. | Compare one effect at a time. Verify pose replay, aligned impact, left/right audio cues and pause recovery. |
| [Publisher examples](https://github.com/PacktPublishing/Learn-Three.js-Fourth-edition) | Test representative importer and animation operations on the installed version before using a sample. | Parse a small original fixture, sample its motion, freeze and resume. Check any third-party asset rights separately. |

These methods reinforce [deterministic checks](../quality/register/u10.md), [observable criteria](../quality/register/u12.md), [pilot testing](../quality/register/u13.md) and [portability](../quality/register/u17.md). No renderer, book, commercial service or performance threshold is mandatory across projects. The source materials establish techniques. Only project evidence can establish a measured result.

## Shared arcade names

Use the [optional passkey procedure](../quality/arcade-names.md) when public rankings need exclusive names. Identify the failure first. Prove that another browser can read a score, that a second key cannot take ownership, and that losing network access keeps the local option. A repository or demo opening is discovery evidence only. Record software versions, origin, database, credential type, failed checks and limitations in the project branch. Repeat with that game's actual hosting and devices.
