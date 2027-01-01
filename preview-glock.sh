#!/usr/bin/env bash
# Optional private preview. Look beside the aiGamJam clone by default.
set -euo pipefail
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if (( $# == 0 )) && [[ -z "${GLOCK_GLB:-}" ]]; then
    set -- "$root/../zombieSurvival"
fi
export DEAD_SIGNAL_ROOT="$root"
exec bash "$root/experiments/e01-survival-loop/game/preview-glock.sh" "$@"
