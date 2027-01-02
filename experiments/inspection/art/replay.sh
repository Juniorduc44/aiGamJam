#!/usr/bin/env bash
# Recreate Trial 01 using a separate checkout and the original committed art sources.
set -euo pipefail
# A headless test cannot service a screenshot request inherited from a studio session.
unset STUDIO_CAPTURE BZ_FRAMES WORKER_CAPTURE WORKER_LOG_TEST WORKER_MOTION FRAME_CONTROL FRAME_OUT
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../../.."
root=$PWD
d=experiments/inspection
[[ $(git branch --show-current) == experimental ]] || { echo 'Use experimental' >&2; exit 1; }
[[ $(git rev-parse --is-shallow-repository) == false ]] || { echo 'Full experimental history required' >&2; exit 1; }
base=$(git log -1 --diff-filter=A --format=%H -- "$d/astra-frame.md")
candidate=$(git log -1 --diff-filter=A --format=%H -- "$d/art/frame.glb")
[[ -n "$base" && -n "$candidate" && "$base" != "$candidate" ]]
git merge-base --is-ancestor "$base" "$candidate"
work=$(mktemp -d "${TMPDIR:-/tmp}/astra01.XXXXXXXX")
work=$(realpath "$work")
printf 'Replay directory %s\nBase %s\nCandidate %s\n' "$work" "$base" "$candidate"
export GODOT_BIN="${GODOT_BIN:-$(command -v godot4 || command -v godot || true)}"
[[ -x "$GODOT_BIN" ]] || { echo 'Set GODOT_BIN to the absolute path of Godot 4.8' >&2; exit 1; }
export GODOT_BIN="$(realpath "$GODOT_BIN")"
git diff --binary "$base" "$candidate" -- "$d/art/frame.py" "$d/game/model.gd" "$d/game/polymer.gdshader" > "$work/source.patch"
git clone --quiet --no-checkout --no-local --branch experimental --single-branch "$root" "$work/replay"
cd "$work/replay"
git checkout -q -B experimental "$base"
[[ -z $(git status --porcelain) && ! -e "$d/art/frame.glb" ]]
audit() {
    "$GODOT_BIN" --headless --path "$d/game" --script "$root/$d/art/audit.gd" -- "--$1" 2>&1 | tee "$work/$1.txt"
    ! grep -q 'ERROR:' "$work/$1.txt" || return 1
    grep '^OTHERS 41 ' "$work/$1.txt" > "$work/$1.sha"
}
audit baseline
bash "$d/frame-trial.sh" control
git apply --check "$work/source.patch"
git apply "$work/source.patch"
python3 "$d/art/frame.py"
git show "$candidate:$d/art/frame.glb" | cmp - "$d/art/frame.glb"
echo 'GLB matches the published bytes'
audit candidate
cmp "$work/baseline.sha" "$work/candidate.sha"
FRAME_CONTROL=control bash "$d/frame-trial.sh" pass02
timeout 180 bash play.sh --test 2>&1 | tee "$work/regression.txt"
if grep -q 'ERROR:' "$work/regression.txt"; then exit 1; fi
bash "$root/$d/art/compare.sh" .verification/frame/{control,pass02} "$work/comparison.jpg"
mismatch=0
for view in side reverse angle near; do
    cmp "$d/views/trial-base/$view.png" ".verification/frame/control/$view.png" || mismatch=1
    git show "$candidate:$d/views/astra01/$view.png" | cmp - ".verification/frame/pass02/$view.png" || mismatch=1
done
if (( mismatch )); then
    echo "Image mismatch. Check display, driver and versions in $work before judging the art." >&2
    exit 1
fi
echo "PASS: rebuilt GLB, 41 other pieces, regression suite and all 8 PNGs. Review $work/comparison.jpg"
