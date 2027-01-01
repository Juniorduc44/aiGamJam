#!/usr/bin/env bash
# Launch the active experiment from the repository root.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
exec bash "$root/experiments/e01-survival-loop/game/play.sh" "$@"
