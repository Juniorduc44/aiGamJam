#!/usr/bin/env bash
# Run from a playtest ZIP or from the game project. Never modify the source clone.
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
repo="${1:?Pass the path to your zombieSurvival clone}"
blob=f51b1442d83d1680d2c074f04a6495c0fe664ba3
if ! git -C "$repo" cat-file -e "$blob^{blob}" 2>/dev/null; then
    echo "Missing the Avigora model. Check your clone includes the experimental branch and its history." >&2
    exit 1
fi
tmp="$(mktemp -d)"
trap 'rm -f -- "$tmp/avigora.glb"; rmdir -- "$tmp"' EXIT
git -C "$repo" cat-file blob "$blob" >"$tmp/avigora.glb"
[[ "$(git hash-object "$tmp/avigora.glb")" == "$blob" ]]
export AVIGORA_GLB="$tmp/avigora.glb"
bash "$here/play.sh" --range-test
bash "$here/play.sh" --range
