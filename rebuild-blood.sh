#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/experiments/blood-zombie/blood"
blood="${BLOOD_BIN:-$(command -v blood || true)}"
blood="${blood:-$HOME/.blood/bin/blood}"
if [[ ! -x "$blood" || "$("$blood" --version)" != "blood 0.0.30 "* ]]; then
    echo "Install pinned Blood 0.0.30 and specify BLOOD_BIN if needed." >&2; exit 1
fi
python3 reference_fixture.py --check
"$blood" check
"$blood" test --engine vm
"$blood" lint
if [[ "${1:-}" == --vm ]]; then exit 0; fi
if [[ -n "${1:-}" ]]; then echo "Usage: bash rebuild-blood.sh [--vm]" >&2; exit 2; fi
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
"$blood" test
"$blood" build -o "$tmp/pose"
"$tmp/pose" > "$tmp/idle.csv"
cmp "$tmp/idle.csv" ../game/idle.csv
printf 'NATIVE BLOOD 0.0.30 / verified pose rows\n' > ../game/pose_source.txt
echo "Native output identical to all 120 checked-in rows."
