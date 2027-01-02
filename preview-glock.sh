#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
if (( $# > 1 )); then
    echo "Usage: bash preview-glock.sh [--frame|--motion|--graphics|--check]" >&2
    exit 2
fi
exec bash play.sh --glock "$@"
