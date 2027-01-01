# F8 evaluation standard · E02.03

[Procedure](CONTEXT.md) · [Evaluator](../_tools/evaluate_logs.py)

| Evidence | Automated check or measurement | Boundary |
| --- | --- | --- |
| ZIP and timeline | Read expected members, compare sequence, elapsed milliseconds, totals by event or rejection reason and last recorded state to summary | Local game exports only, up to 32 MiB expanded per archive. Elapsed time includes menus. |
| Range | Match interactions and incoming history to events, check press order, source, attack and impact IDs, ammo bounds, damage arithmetic, kill eligibility and totals | Ammo bounds do not establish reload or cooldown timing. Incoming checks compare records only. |
| Behavior | Count contacts per fired shot, rejected presses by reason, shots per drill and completed reloads | No shots means undefined accuracy. A Crossing shot alone cannot prove movement or aim quality. |
| Extraction | Count session shots and hit flags, show current run shots, cells and kills separately | No per-impact history in this mode. |
| Repeated F8 | Validate every archive, display highest valid report number per session | Cumulative snapshots overlap. Investigate failures even when an earlier snapshot survives. |

## Review and follow-up
Use PASS for verified checks, FAIL for a failed check, NOT_TESTED for missing evidence, OBSERVATION for measured behavior and REVIEW for a question needing judgment. A file failure alone does not establish a gameplay defect. The reviewer assigns REVIEW and priority using reproduction, impact and the experiment question.

Compare separate sessions under matching build, mode, drill and controls. Use a fresh launch per drill for isolated session totals. Record counts alongside percentages, compare equal exposure and note any changed conditions. Reproduce a suspected regression with the same drill after correction. Human feedback is needed for readability and fun.

For each reviewed result record build, mode, local evidence reference, hypothesis, finding, scope, disposition, next action and retest outcome. Link a sanitized note to its experiment. Keep raw identifiers and paths local. Recheck the evaluator when the export format or game rules change.
