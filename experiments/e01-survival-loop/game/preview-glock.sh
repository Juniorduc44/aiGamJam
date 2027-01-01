#!/usr/bin/env bash
# Run from a playtest ZIP or from the game project. Never modify the source clone.
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
if (( $# > 1 )) || [[ "${1:-}" == --help ]]; then
    echo 'Usage: bash preview-glock.sh [path/to/zombieSurvival] or GLOCK_GLB=/path/to/glock.glb bash preview-glock.sh'
    if (( $# > 1 )); then exit 2; fi
    exit 0
fi
if (( $# == 0 )) && [[ -n "${GLOCK_GLB:-}" ]]; then
    [[ -f "$GLOCK_GLB" ]] || { echo "Cannot find $GLOCK_GLB" >&2; exit 1; }
    export GLOCK_GLB="$(realpath -- "$GLOCK_GLB")"
    bash "$here/play.sh" --range-test
    exec bash "$here/play.sh" --range
fi
repo="${1:-$here/../zombieSurvival}"
if [[ ! -d "$repo" ]]; then
    echo "Clone not found: $repo" >&2
    echo 'Run bash preview-glock.sh /path/to/zombieSurvival or bash play.sh for the placeholder.' >&2
    exit 1
fi
blob=f51b1442d83d1680d2c074f04a6495c0fe664ba3
if ! git -C "$repo" cat-file -e "$blob^{blob}" 2>/dev/null; then
    echo "Missing the Glock model. Check your clone includes the experimental branch and its history." >&2
    exit 1
fi
tmp="$(mktemp -d)"
trap 'rm -f -- "$tmp/glock.glb"; rmdir -- "$tmp"' EXIT
git -C "$repo" cat-file blob "$blob" >"$tmp/glock.glb"
[[ "$(git -C "$repo" hash-object --no-filters "$tmp/glock.glb")" == "$blob" ]]
export GLOCK_GLB="$tmp/glock.glb"
bash "$here/play.sh" --range-test
bash "$here/play.sh" --range
