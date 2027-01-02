#!/usr/bin/env bash
set -euo pipefail
# Pass two existing checkouts and a fresh evidence directory.
art=$(cd "$(dirname "$0")" && pwd)
out=$(realpath -m "$3")
mkdir "$out"
for version in base candidate; do
    root="$1"
    if [[ "$version" == candidate ]]; then root="$2"; fi
    for angle in side oblique; do
        name="${version}_$angle"
        timeout 60 "${GODOT_BIN:-godot}" --headless --path "$root/experiments/inspection/game" --script "$art/board.gd" -- "$out/$name.glb" "--$angle" "--$version" > "$out/$name.txt" 2>&1
        [[ $(grep -c ' | ' "$out/$name.txt") == 42 ]]
        if grep -q 'ERROR:' "$out/$name.txt"; then exit 1; fi
        blender -b --factory-startup -t 8 --python-exit-code 1 -P "$art/render_board.py" -- "$out" "$name" > "$out/$name.log" 2>&1
        convert "$out/$name.png" -quality 95 "$out/$name.jpg"
    done
done
cd "$out"
for angle in side oblique; do
    convert "base_$angle.png" "candidate_$angle.png" -compose blend -define compose:args=50,50 -composite -quality 95 "overlay_$angle.jpg"
    convert "base_$angle.png" "candidate_$angle.png" -compose difference -composite -quality 95 "diff_$angle.jpg"
done
sha256sum *.jpg > manifest.txt
