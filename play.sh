#!/usr/bin/env bash
# E02.03 — firing range by default. Use --extraction for E01.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export DEAD_SIGNAL_ROOT="$root"
exec bash "$root/experiments/e01-survival-loop/game/play.sh" "$@"
