#!/usr/bin/env bash
set -euo pipefail
cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
engine="${GODOT_BIN:-}"
if [[ -z "$engine" ]]; then
    for candidate in "$HOME/Downloads/games/Godot_Engine/Godot_v4.8-stable_linux.x86_64" "$PWD/Godot_v4.8-stable_linux.x86_64" "$(command -v godot4 || true)" "$(command -v godot || true)"; do
        if [[ -x "$candidate" && "$("$candidate" --version)" == 4.8* ]]; then
            engine="$candidate"; break
        fi
    done
fi
if [[ -z "$engine" || "$("$engine" --version)" != 4.8* ]]; then
    echo "Godot 4.8 required: GODOT_BIN=/full/path/to/godot bash play.sh" >&2; exit 1
fi
project="$PWD/experiments/blood-zombie/game"
case "${1:-}" in
    "") exec "$engine" --path "$project" ;;
    --test) exec "$engine" --headless --path "$project" --script res://tests/check.gd ;;
    *) echo "Usage: bash play.sh [--test]" >&2; exit 2 ;;
esac
