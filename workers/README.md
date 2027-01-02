# Optional Cloudflare entry for EXTRACTION scores

The game already serves its own [score API](../experiments/extraction/server/handler.mjs). The [Cloudflare entry](leaderboard-proxy.js) calls that same handler when the API needs to run separately. Use one API deployment per game origin. A GitHub token alone cannot publish a score.

## Setup

1. Install the [game dependencies](../experiments/extraction/package.json) with `npm ci --prefix experiments/extraction`. For a separate deployment, point Wrangler at `workers/leaderboard-proxy.js`. Route `/challenge`, `/submit` and `/data/leaderboard.json` on the same HTTPS origin as the game. Keep the origin and relying party ID consistent with the app's [passkey configuration](../experiments/extraction/server/passkeys.mjs).
2. Bind the game's D1 database as `DB` and apply the game's SQL migrations before serving requests. The API needs the same name registrations and challenges as the game. Without this binding the adapter returns HTTP 503. Rate limit public requests at the edge.
3. To enable the optional public mirror, install the [receiver](../.github/workflows/update-leaderboard.yml) and [validator](../_tools/validate_score.mjs) on the default branch `main`, alongside the [checkpoint tool](../_tools/checkpoint.py). Allow GitHub Actions to push to `browser-edition`. Preserve the [score array](../data/leaderboard.json) and valid receipt there.
4. Set `GITHUB_TOKEN` only on the server handling authorized score writes. For Wrangler use `npx wrangler secret put GITHUB_TOKEN --name YOUR_WORKER_NAME` and enter a short-lived fine-grained token scoped to this repository with Contents read and write for dispatch. Keep secrets out of client builds, source and logs. Omit the secret to leave GitHub mirroring off.

## Verification

Run `node --test _tools/test_validate_score.mjs` with Node 24. Tests use a mock outbound connection. A correctly hashed score with no passkey proof must fail before a score insert or GitHub dispatch.

The server verifies the player's passkey and saves a new score in D1 before scheduling the optional mirror. The hash checks payload consistency. It cannot authenticate a player or prove fair play. A dispatch acknowledgment only confirms queuing. Verify the Actions run and the public score array to check the mirror. Published names, stats, timestamps and hashes persist in Git history.
