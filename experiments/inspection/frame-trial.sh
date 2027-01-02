#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."
[[ $(git branch --show-current) == experimental ]] || { echo "Use experimental" >&2; exit 1; }
[[ $# == 1 && $1 =~ ^[a-zA-Z0-9_-]+$ ]] || { echo "Usage: bash experiments/inspection/frame-trial.sh RUN_ID" >&2; exit 2; }
engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
    for bin in "$HOME/Downloads/games/Godot_Engine/Godot_v4.8-stable_linux.x86_64" "$PWD/Godot_v4.8-stable_linux.x86_64" "$(command -v godot4 || true)" "$(command -v godot || true)"; do
        if [[ -x "$bin" && "$("$bin" --version)" == 4.8.* ]]; then engine=$bin; break; fi
    done
fi
[[ -x "$engine" && "$("$engine" --version)" == 4.8.* ]] || { echo "Set GODOT_BIN to Godot 4.8" >&2; exit 1; }
dir=experiments/inspection
# The archived Trial 01 replay runs its original script in its own checkout.
# This viewer has its own studio visibility contract and the same camera locks.
sha256sum -c "$dir/finish.sha256"
base="$dir/views/trial-base"
if [[ -n "${FRAME_CONTROL:-}" ]]; then
    [[ "$FRAME_CONTROL" =~ ^[a-zA-Z0-9_-]+$ ]]
    base="$PWD/.verification/frame/$FRAME_CONTROL"
    [[ -f "$base/complete" ]]
    (cd "$base"; sha256sum -c shots.sha256)
fi
export FRAME_OUT="$PWD/.verification/frame/$1"
mkdir -p "$PWD/.verification/frame"
mkdir "$FRAME_OUT"
if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]] && command -v xvfb-run >/dev/null; then
    display=(xvfb-run -a -s "-screen 0 1280x720x24")
else
    display=()
fi
{
    git rev-parse HEAD
    "$engine" --version
    sha256sum "$dir/game/"{studio.gd,studio.tscn,project.godot,frame_trial.gd,model.gd,polymer.gdshader}
} >"$FRAME_OUT/manifest.txt"
driver=()
if [[ -n "${DISPLAY:-}" ]]; then driver=(--display-driver x11); fi
timeout 180 "${display[@]}" "$engine" "${driver[@]}" --rendering-driver opengl3 --audio-driver Dummy --path "$dir/game" --fixed-fps 20 --script res://frame_trial.gd 2>&1 | tee "$FRAME_OUT/run.log"
grep -qx FRAME_CAPTURE_OK "$FRAME_OUT/run.log"
if grep -Eq 'ERROR:|SCRIPT ERROR' "$FRAME_OUT/run.log"; then exit 1; fi
for view in side reverse angle near; do
    shot="$FRAME_OUT/$view.png"
    [[ $(identify -format '%wx%h' "$shot") == 1280x720 ]]
    [[ $(convert "$shot" -format '%[fx:standard_deviation>0.01]' info:) == 1 ]]
    (cd "$FRAME_OUT"; sha256sum "$view.png") >> "$FRAME_OUT/manifest.txt"
    prior="$base/$view.png"
    [[ -f "$prior" ]]
    convert "$prior" "$shot" +append "$FRAME_OUT/$view-pair.jpg"
    convert "$prior" "$shot" -compose blend -define compose:args=50,50 -composite "$FRAME_OUT/$view-overlay.png"
    convert "$prior" "$shot" -compose difference -composite "$FRAME_OUT/$view-diff.png"
    convert "$FRAME_OUT/$view-diff.png" -format "$view mean absolute pixel change %[fx:mean]\\n" info: | tee -a "$FRAME_OUT/manifest.txt"
done
(cd "$FRAME_OUT"; sha256sum side.png reverse.png angle.png near.png >shots.sha256)
printf '%s\n' "$base" > "$FRAME_OUT/complete"
echo "Evidence in $FRAME_OUT"
