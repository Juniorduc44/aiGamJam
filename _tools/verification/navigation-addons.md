# Optional add-ons · isolated trials

2027-01-02 UTC · Codex · Debian 13 x86-64, Godot 4.8 Standard 6b1d9928d. [Tool routing](../CONTEXT.md) · [R007](../../research/sources/R007.md) · [Navigation plan](../../experiments/awareness-navigation.md).

**Decision.** Keep the dependency-free SceneTree suites in the game. All four candidates are installed only in separate ignored projects under `.verification/navigation/`. V3 applies solely to the headless actions below. No claim about editor UX, production adoption, shipping rights, security certification or exports. No purchase. Review the included MIT notices and separate logo, dependency and asset terms before any redistribution.

| Private project and pinned source | Exercise and result | Next use and stop condition |
|---|---|---|
| Gut · [GUT 9.6.1](https://github.com/bitwes/Gut/releases/tag/v9.6.1) | One GDScript test. Three-cell path then occupied middle cell. Passed, wrong length exited 1, restored pass. | First candidate for an isolated parameterized grid suite if duplicated fixtures grow. Keep only with clearer failure reports and identical game results. |
| gdUnit4 · [GdUnit4 6.2.3](https://github.com/godot-gdunit-labs/gdUnit4/releases/tag/v6.2.3) | Same test and negative control, exit 100 then restored 0. XML and HTML generated privately. | Consider if CI requires structured reports. Choose one runner. |
| beehave · [Beehave 2.9.3](https://github.com/bitbrain/beehave/releases/tag/v2.9.3) | A sequence with a visibility condition returned failure when hidden, success after blackboard update. | First behavior-tree candidate for an isolated patrol branch. Replay the same sensory history, reject any hidden tracking or delayed lethal interruption. |
| limboai · [LimboAI 1.9.0](https://github.com/limbonaut/limboai/releases/tag/v1.9.0) | Linux editor GDExtension for 4.8 loaded. Created BehaviorTree and Blackboard, round-tripped a vector and checked an absent key. | Consider for hierarchical behaviors only after comparing interruption semantics, native export coverage and maintenance. No full behavior test yet. |

## Reproduction and limitations

Use a separate empty compatibility project per row. Fetch the first three tag ZIPs from GitHub codeload and the fourth release's gdextension-4.8 ZIP. Check SHA-256 before extracting only each add-on and its notices. Omit non-Linux and export binaries. The first three hashes identify inspected downloads. The fourth matched GitHub's asset digest. These are provenance checks, not signatures.

| Project | Archive SHA-256 |
|---|---|
| Gut | `3901c72603b7573d7772cad2462f50a0f50ba8748e38f8727599344ce3aadfef` |
| gdUnit4 | `8fb1a298af110be6d73067af66132bf036049deb6d5929d4a16756e18d2228bb` |
| beehave | `6299d8c42a29c2a44fabb2a43113067997fac5908c7748645da6958329c9951c` |
| limboai | `c518d61e2d9e4e8a1224eb2f92181af6ad3f4f407948db5b584e9c1cc435da53` |

The local `run` wrapper clears the environment, uses a per-project home, limits time to 30 seconds and uses no-new-privileges, Landlock and a socket filter. Access is limited to runtime files and the candidate project. Docker unavailable. Inspected update and subprocess call sites. Network access was unnecessary for the smoke tests. The isolated editor initially crashed even on a blank control. Priming the documentation and font caches from an empty project allowed import. LimboAI's first import also aborted, then exited 0 on retry. Editor initialization reported socket and image errors under restrictions. All four final command-line tests exited 0 without engine errors. Keep editor integration unverified.

On this prepared workstation, from `.verification/navigation/`, run each command and inspect its exit status and assertions separately.

```bash
bash run Gut -s addons/gut/gut_cmdln.gd -gdir=res://test -gexit
bash run gdUnit4 -s addons/gdUnit4/bin/GdUnitCmdTool.gd --ignoreHeadlessMode -a res://test
bash run beehave -s test.gd
bash run limboai -s test.gd
```

Fixtures stay in the private projects. For the runner negative control, change expected length from 3 to 4 on the open 3 × 1 grid, require failure, restore 3 and require success. Re-evaluate on any source, hash, OS, permission, ABI or engine change. Removing the four private trial directories retires the experiments without changing the game.
