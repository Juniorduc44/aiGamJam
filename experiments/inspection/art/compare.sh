#!/usr/bin/env bash
# Pair actual renders at identical crops within each row. No color correction.
set -euo pipefail
[[ $# == 3 ]] || { echo "Usage: bash compare.sh CONTROL CANDIDATE OUTPUT.jpg" >&2; exit 2; }
convert \( "$1/side.png" "$2/side.png" -crop 920x554+180+78 +repage +append \) \
        \( "$1/angle.png" "$2/angle.png" -crop 920x554+180+18 +repage +append \) \
        -append -quality 94 "$3"
