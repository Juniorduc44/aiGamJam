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
    --worker) exec "$engine" --path "$project" res://worker.tscn ;;
    --glock)
        studio="$PWD/experiments/inspection/game"
        case "${2:-}" in
            "") exec "$engine" --path "$studio" ;;
            --frame) exec "$engine" --path "$studio" --script res://open_frame.gd ;;
            --motion) exec "$engine" --path "$studio" --script res://motion_view.gd ;;
            --graphics) exec bash experiments/inspection/graphics.sh "$engine" ;;
            --check) unset STUDIO_CAPTURE
                     exec "$engine" --headless --path "$studio" --script res://check.gd ;;
            *) echo "Usage: bash preview-glock.sh [--frame|--motion|--graphics|--check]" >&2; exit 2 ;;
        esac ;;
    "") exec "$engine" --path "$project" ;;
    --test)
        profile="$(mktemp -d)"
        trap 'rm -rf -- "$profile"' EXIT
        export BZ_TEST_PROFILE=1 XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
        "$engine" --headless --path "$PWD/experiments/inspection/game" --script res://check.gd
        env -u REVIEW_IMAGES "$engine" --headless --fixed-fps 60 --path "$PWD/experiments/inspection/game" --script res://review_test.gd
        "$engine" --headless --path "$project" --script res://tests/check.gd
        "$engine" --headless --path "$project" --script res://tests/worker.gd
        "$engine" --headless --path "$project" --script res://tests/character_check.gd
        "$engine" --headless --path "$project" --script res://tests/persistence_check.gd -- write
        "$engine" --headless --path "$project" --script res://tests/persistence_check.gd -- read ;;
    *) echo "Usage: bash play.sh [--worker|--glock|--test]" >&2; exit 2 ;;
esac
