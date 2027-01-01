# Capability discovery before declaring inability
A missing native capability is not proof that a task is impossible. Define the intended outcome, operating environment, permission and acceptance criteria.

1. Check native tools and accessible APIs; inspect installed CLI utilities, package managers and local files without exposing secrets.
2. Search the [workspace tool registry](../_tools/registry.json) and existing project tools. Prefer headless mode, CLI, scripting API, supported file formats, or existing automation. If GUI is essential, assess authorized desktop/browser/VNC access; never assume access exists.
3. If unavailable, apply [structured research](research-methods.md): official docs, public source repositories, package catalogs, issue trackers, alternate terminology. Research before reinventing. Search only authorized public/connected material.
4. Evaluate candidate functionality, platform/version, cost, provenance, license, security, permissions and maintenance. Do not treat popularity, a badge or an unknown maintainer as certification or disqualification.
5. If use/installation is authorized, apply [verification](tool-verification.md). Reuse verified tools; record version and evidence. Do not download or run arbitrary code blindly, bypass permissions, install system-wide, incur unapproved costs, or disclose credentials.
6. If no candidate is suitable, assess the smallest custom script's feasibility and expected benefit. If not justified, use another authorized execution method, defer, or block only dependent work. Record attempts, exact limitation, alternative and next step.
Set a task-appropriate search/time/retry budget; after two materially distinct unsuccessful approaches reassess evidence and cost rather than repeating blindly. A missing tool, denied permission, unavailable environment and failed functionality are different statuses.
