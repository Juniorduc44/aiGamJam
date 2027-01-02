# Optional passkeys for arcade names

Use this pattern when players want to keep a name on a shared leaderboard. It adds no required QA checks. Keep guest play, local saves and leaderboard browsing available without sign-in. Ask for a passkey only when the player chooses to publish. Show which fields will become public before asking.

A verified passkey establishes control of a registered credential. Establishing a person's real identity requires a separate trust process. Neither a passkey nor a client-generated score hash proves that someone played a run fairly.

## From a local run to a published score

Use a stable HTTPS origin, a configured WebAuthn relying party ID, a trusted server and persistent storage. Decide how the server compares names, including case, whitespace and Unicode normalization. Preserve the display spelling separately. Use an opaque account ID for credentials. A local label never reserves a public name.

```mermaid
flowchart TD
 A[Guest finishes a run] --> C{Publish?}
 C -->|No| D[Offer local save or retry]
 C -->|Yes| E{Server finds name?}
 E -->|New| F[Create passkey]
 E -->|Known| G[Use registered passkey]
 F --> H{Server verifies response?}
 G --> H
 H -->|No or cancelled| D
 H -->|Yes| I{Claim or confirm owner atomically}
 I -->|Conflict| D
 I -->|Success| J[Store score and confirm publication]
```

- Bind a fresh, expiring, single-use server challenge to the operation, name key and exact run. Verify the challenge, expected origin, relying party ID and user verification with a maintained WebAuthn implementation. For returning players, verify against the credential registered to that account.
- After successful registration, enforce uniqueness of the name key with an atomic database insert. A racing claim must never overwrite the winner's credential. A cancelled prompt leaves the name available.
- Validate the score server-side. Deduplicate retries and label the result **Global** only after confirmed storage. Send downstream copies only from the authorized server. Keep **Local** or **Session** visible if confirmation is unavailable.
- Explain recovery before enrollment. Typing a name cannot replace a lost passkey. Offer a previously registered alternative or an independently verified recovery process if supported. Otherwise retain guest play and let the player choose a new name.

## Functional checks with two synthetic authenticators

Use a disposable test database and two isolated browser profiles with independent virtual authenticators A and B. Disable credential sharing and sync. Point both at the same test origin. Use fictional names and runs. Inspect the stored owner, score count and any outgoing copies after each action.

| Action | Expected result |
|---|---|
| Play as a guest, decline publication, then cancel a registration. | Local play continues. No name is claimed and no score is published. |
| A registers a new name and publishes, then returns with a second run. | The second prompt authenticates the existing credential. One owner and two scores persist. |
| B enters A's name and then an equivalent spelling under the chosen rules. | Neither attempt changes ownership or adds a score. B can register a different name. |
| A and B both start registration for the same unused name before either finishes. | Exactly one claim succeeds. Only the winner can publish under that name. |
| Retry a completed run, expire a challenge, then change a run before confirmation. | No duplicate appears. Expired or mismatched confirmations cannot publish. |

Record the build, browser, test origin, observed counts and any gaps. Keep credential material and raw responses out of reports. Virtual tests leave physical device prompts, sync and recovery unverified.

## Verify the ranking separately

For one position per owner, keep the original runs and select the strongest run per owner before limiting the results. Specify tie breaks and a stable order for exact ties. Treat only the server response as the ranking. Keep browser history visibly separate. Test a better score followed by a weaker attempt, then a retry and a reload from an empty profile. The same best run should hold the same position across profiles. Never assign an old unsigned score to a new owner based on spelling alone.

## Troubleshooting

- **No prompt** — Check the secure context, browser support, explicit player gesture and whether an embedded frame restricts WebAuthn. Retry in a top-level tab.
- **A returning player sees registration** — Check the origin, database binding and name comparison rules before allowing a new claim. If the credential is unavailable, use the documented recovery path.
- **The board looks stale** — Compare the server receipt with the stored run and fresh leaderboard response. Check caches and delayed copies before retrying publication.

For further work, follow [research methods](../_shared/research-methods.md) and [tool verification](../_shared/tool-verification.md). See the [WebAuthn specification](https://www.w3.org/TR/webauthn-3/) and the optional SimpleWebAuthn [browser](https://simplewebauthn.dev/docs/packages/browser) and [server](https://simplewebauthn.dev/docs/packages/server) guides.

## Exact-alias variant (EXTRACTION)
When exact spelling is the product requirement, use binary comparison of valid Unicode scalar sequences without folding, trimming or normalizing. Give each alias an independent opaque ID; link a new alias to an existing opaque account only after a verified passkey assertion bound to that exact alias. Rank by alias ID, not account. Test case, decomposed/composed characters, width, punctuation, RTL, CJK, emoji, markup rendered as text, and blocked non-display controls. Distinct spelling does not imply distinct owners; a reused exact spelling must still verify its owner. Keep all published runs, and distinguish unranked confirmed history from local-only runs. For migration, preserve existing signed payloads and credential keys and never promote unsigned history.
