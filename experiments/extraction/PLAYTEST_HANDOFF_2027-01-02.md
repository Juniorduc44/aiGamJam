# EXTRACTION — January 2 playtest handoff

Status: requirements captured; implementation, tests and deployment pending. Submission horizon: 27 days as reported by owner. Continue from browser-edition; read START_HERE.md and applicable workflow/SOP before changes. Preserve existing functionality and public scores.

## Immediate gameplay
- Swap game damage values: rifle 52, pistol 38; headshot multiplier 4. Cap zombie HP at 152 (wave five); thereafter scale horde population, not health. Tune multiplier and simultaneous active counts with performance tests; target larger hordes (50–80 discussed, not a fixed cap).
- Four directional armor slots (front/rear/left/right), 25 points each; small independent shield icons, no armor bar. Pickups start wave 3, auto-equip on contact. Protected direction loses 5 armor per hit, no health damage; unprotected direction loses 9 health. Constant across waves. One pickup repairs one damaged equipped shield first; only if none damaged, fill one empty slot. No spillover or simultaneous repair/expansion. Decide deterministic tie/slot order and document it; test broken directions and full inventory.
- Preserve three-second countdown, wave and total kills, two-case weapon tradeoff, medkit XP progression and settings.

## Leaderboard
- Independent global rank beside each displayed statistic; golden #1. Clicking statistic opens its own sorted board; first-place username gold only in that category. Define metric direction, ties, eligibility and whether best per metric or best-run snapshot; document decisions and avoid double counting.
- Share achievement image with public username, rank, metric, date, branding and game URL; native sharing where supported, PNG and copy-link fallback. No private credential data.
- Dedicated Passwordless Leaderboard Access screen for unregistered players entering leaderboard; explain passkey and upcoming device prompt before invoking it. Username field, compact Continue button, returning-player sign-in and skip/browse public board. Guest play remains available.
- Verify real device passkey registration and cross-browser public persistence; earlier virtual-authenticator tests are not proof of physical-device flow. Preserve username uniqueness and existing records.

## Exploratory / not finalized
- Composite clubs mixing normalized kills, survival time and precision; illustrative 1000-point formula only, not approved thresholds. Avoid duplicate accuracy metrics, minimum sample sizes, exploit testing, version qualification standards and reevaluate if standards change.
- Encrypted case contents, evidence/key fragments, branching intelligence access tree, revisitable levels, voluntary extraction risk, technological conspiracy story. Back burner until submission-critical work is stable.

## Completion gates
Read existing project workflow and source; establish baseline; implement in small checkpoints; add unit, integration, browser regression and load/performance tests; verify UI and public persistence; document results, screenshots, commits and blockers. Publish only verified build to existing public site when deployment capability is available. Do not claim completion with pending tests or unverified deployment. Resume from first unresolved gate; no restart required.

## Persistent records and account administration — final voice-session amendment
- Hard compatibility requirement: preserve global scores, usernames and registered passkey credentials across all releases. Old and new clients must continue reading the same persistent leaderboard; maintain compatible read APIs, back up before migrations, and test migration/rollback against existing records. Record game version with new scores; do not invent versions for historical scores. Never reset scores automatically.
- Owner-only administrative controls: reset all scores without deleting identities or credentials; reset one player's scores without deleting identity; explicitly delete a selected account (username, server-side credentials and associated records). Require server-side authorization, explicit confirmation and audit trail. No destructive action is authorized by this handoff itself.
- Player-controlled username retirement/deletion policy remains UNRESOLVED. Owner is considering allowing a player to abandon a username while retaining historical scores, then choose a new username. Do not implement irreversible player deletion or name reuse until approved. Proposed reserved retired names are not finalized.
- Passkeys can be synced or device-bound; verify cross-device authentication and assess multiple credentials per account/recovery without weakening ownership. The user observed the real registration prompt; successful physical-device registration and cross-device persistence are not independently verified here.
- Resume instruction: continue EXTRACTION from this checkpoint, update it after each verified milestone, follow existing SOPs and do not mark pending tests as passed. No background implementation or deployment is currently confirmed running.

## Continuation checkpoint — candidate combat milestone
See [iteration 03](iteration-03.md). Combat tuning, directional armor, HUD/pickup and tests implemented in source; 55 tests passed, two virtual-browser tests skipped; explicit Chromium launch failed due to missing executable; client and worker builds passed. Not deployed. The next action is to solve version-specific validation, version metadata and legacy-client high-horde compatibility before publishing. The prior public version, data and passkeys are unchanged. Then implement remaining leaderboard, access, share and admin requirements; keep clubs and retirement policy deferred.

## Continuation checkpoint — category and access candidate
See [iteration 04](iteration-04.md). Source now includes passwordless access, category-specific global records, per-stat best ranks, gold leader styling and achievement PNG/native share. 57/59 tests passed (two browser tests unavailable); client and Worker compiled. No production release. Next implement version-aware writes/migration tests and owner-only audited administration; cannot claim complete cross-version ranks until cached v4 client validator limitation has a solution. Physical passkey, live persistence, UI and hardware checks remain release gates.

## Continuation checkpoint — version and owner administration candidate
See [iteration 05](iteration-05.md). Additive local migration and server-side owner administration API implemented/tested. 60/62 tests passed, two virtual browser tests unavailable; seven root validator/relay tests passed, both builds passed. No production database migration, credentials, scores, secret provisioning or deployment changed. Next checkpoint requires owner decision on refresh for cached legacy clients, browser/actual passkey/sharing, load and target hardware checks, migration backup/verification, then release. Owner API is disabled without a server secret; owner deletion reserves a name fingerprint, player retirement and clubs remain deferred.

## Latest checkpoint — browser and stress evidence
See [iteration 06](iteration-06.md). Managed Chrome verified live candidate HUD, pause, dedicated passwordless access, public browse, category rank badges, gold category leader and actual PNG download using temporary synthetic read-only records. 80-enemy simulation correct across twelve seeds, 63 tests total (61 passed, two virtual-authenticator tests unavailable; zero failures); seven root tests passed, both builds compiled. Preview stopped, no production data altered. Continue with the owner decision on refreshing cached v4 tabs, actual passkey registration/authentication (including cross-device), native share and GPU timing, and safe D1 migration/backup before production release.

## Exact-identity amendment and checkpoint
Owner requires exact case-sensitive Unicode names, many distinct aliases per passkey and culturally inclusive names. See [iteration 07](iteration-07.md) for implementation, migration findings, constraints and verification. 65/67 tests passed (two virtual-browser skipped), seven root tests passed, client and Worker compiled. Live D1 read-only showed three authenticated runs, including two exact spellings previously folded together; no production write performed. Owner accepted refreshing outdated cached clients. Continue from physical-passkey and UI verification, target GPU test, pre-migration backup and production release gates. Player retirement and club scoring remain undecided.
