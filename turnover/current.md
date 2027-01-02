# Turnover 006 · 2 January 2027 · skeleton

Previous verified checkpoint `475e49f4f4f667b34be0518335e52114a62356e5feaaec2e9fd7388c63de4017`. Follow [the browser flow](../quality/browser-games.md) for browser targets. The [repair guide](../quality/browser-fixes.md) now traces a game freeze from invalid elapsed time through camera and positional audio. The [ranking guide](../quality/arcade-names.md) includes owner-level best runs and independent browser checks.

Nine evidence checks, six frame sampler checks and four [first-frame fixtures](../_tools/test_browser_time_check.mjs) exercise these tools with synthetic inputs. Next, attach the [probe](../_tools/browser_time_check.mjs) to the target game, test start and resume, then run the built export. Hardware timing, live storage and device checks remain project-specific. No project assets, credentials or books are required. The QA register is unchanged.
