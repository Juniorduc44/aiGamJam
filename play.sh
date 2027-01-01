#!/usr/bin/env bash
# E02.02 — firing range by default. Use --extraction for E01.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
exec bash "$root/experiments/e01-survival-loop/game/play.sh" "$@"
