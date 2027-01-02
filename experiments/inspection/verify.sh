#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/blood"
blood="${BLOOD_BIN:-$HOME/.blood/bin/blood}"
[[ "$("$blood" --version)" == "blood 0.0.30 "* ]]
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
cp main.blood package.blood "$tmp/"
python3 - "$tmp" <<'PY'
import sys,pathlib
rows=pathlib.Path('../game/motion.txt').read_text().splitlines()
if len(rows)!=101 or any(not x.isascii() or not x.isdecimal() for x in rows): raise ValueError('bad samples')
with (pathlib.Path(sys.argv[1])/'samples.blood').open('w') as f:
    print('namespace spread\n\ntest "all display samples" {',file=f)
    for i,v in enumerate(rows): print(f'    assert ease({i}) == {v}',file=f)
    print('}',file=f)
PY
cd "$tmp"
"$blood" check
"$blood" test --engine vm
"$blood" lint
