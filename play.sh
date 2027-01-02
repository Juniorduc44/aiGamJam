#!/usr/bin/env bash
# E02.03 — firing range by default. Use --extraction for E01.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export DEAD_SIGNAL_ROOT="$root"
# The private checklist is optional. The standalone game still needs only Godot.
case "${1:-play}" in
    play|--range|--extraction)
        if command -v python3 >/dev/null && [[ -f "$root/_tools/evaluate_logs.py" ]]; then
            export DEAD_SIGNAL_EVALUATOR="$root/_tools/evaluate_logs.py"
        fi ;;
esac
exec bash "$root/experiments/e01-survival-loop/game/play.sh" "$@"
