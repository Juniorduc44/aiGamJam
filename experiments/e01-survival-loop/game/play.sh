#!/usr/bin/env bash
# Portable Godot 4.8 launcher for extraction and range.
# Local engine only. Optional verified model retrieval for the range.
set -euo pipefail
project="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
filename=Godot_v4.8-stable_linux.x86_64
engine_home="${GODOT_ENGINE_DIR:-${HOME}/Downloads/games/Godot_Engine}"
cache="${XDG_CACHE_HOME:-${HOME}/.cache}/dead-signal/engine"
mode="${1:-play}"
echo 'Dead Signal E02.03 | default: firing range | --extraction: E01 | preview: bash preview-glock.sh'
if (( $# > 1 )); then
    echo 'Usage: bash play.sh [--range|--extraction|--range-test|--diagnose|--test|--import|--help]' >&2
    exit 2
fi
case "$mode" in
    --help|-h)
        echo 'Usage: bash play.sh [--range|--extraction|--range-test|--diagnose|--test|--import|--help]'
        echo 'GODOT_BIN=/absolute/path overrides discovery; GODOT_ENGINE_DIR overrides the download folder.'
        echo 'If only a trusted existing Godot ZIP is present, it is extracted to the private user cache.'
        exit 0 ;;
    play|--range|--extraction|--range-test|--diagnose|--test|--import) ;;
    *) echo "Unknown option: $mode (see --help)" >&2; exit 2 ;;
esac

valid_engine() {
    local version
    [[ -f "$1" && -x "$1" ]] || return 1
    version="$("$1" --version 2>/dev/null)" || return 1
    [[ "$version" == 4.8.* || "$version" == 4.8 ]]
}

engine=""
if [[ -n "${GODOT_BIN:-}" ]]; then
    if ! valid_engine "$GODOT_BIN"; then
        echo "GODOT_BIN does not point to an executable Godot 4.8: $GODOT_BIN" >&2
        exit 1
    fi
    engine="$GODOT_BIN"
else
    # The user may have a portable editor, rather than a command registered on PATH.
    candidates=("$engine_home/$filename" "$project/$filename" "$project/../$filename"
                "$cache/$filename" "$(command -v godot4 || true)" "$(command -v godot || true)")
    for candidate in "${candidates[@]}"; do
        if [[ -n "$candidate" ]] && valid_engine "$candidate"; then
            engine="$candidate"
            break
        fi
    done
fi

if [[ -z "$engine" && -f "$engine_home/$filename.zip" ]]; then
    if ! command -v python3 >/dev/null; then
        echo "Existing ZIP found but Python 3 is unavailable; extract it manually to $engine_home." >&2
        exit 1
    fi
    echo "Using existing local Godot ZIP: $engine_home/$filename.zip"
    echo "Only use this archive if it came from a trusted source."
    mkdir -p -- "$cache"
    scratch="$(mktemp "$cache/.godot-XXXXXXXX")"
    trap 'rm -f -- "$scratch"' EXIT
    python3 -I - "$engine_home/$filename.zip" "$filename" "$scratch" <<'PY'
import shutil, sys, zipfile
archive, member, destination = sys.argv[1:]
with zipfile.ZipFile(archive) as z:
    info = z.getinfo(member)
    if not 0 < info.file_size <= 1024 * 1024 * 1024 or info.is_dir():
        raise SystemExit("Unexpected Godot archive member size or type")
    with z.open(info) as source, open(destination, "wb") as target:
        shutil.copyfileobj(source, target)
PY
    chmod 700 -- "$scratch"
    if ! valid_engine "$scratch"; then
        echo "Existing archive did not contain a working Godot 4.8 engine." >&2
        exit 1
    fi
    # Use the verified temporary binary; publish atomically without overwriting a concurrent install.
    if [[ ! -e "$cache/$filename" ]]; then
        mv -n -- "$scratch" "$cache/$filename"
    fi
    if valid_engine "$cache/$filename"; then
        engine="$cache/$filename"
        rm -f -- "$scratch"
        trap - EXIT
    else
        echo "Cannot validate cached Godot; inspect $cache/$filename manually." >&2
        exit 1
    fi
fi

if [[ -z "$engine" ]]; then
    printf 'Godot 4.8 was not found. Checked portable path: %s\n' "$engine_home/$filename" >&2
    echo 'Point GODOT_BIN at the extracted executable, or install the official matching editor manually.' >&2
    exit 1
fi

# Canonicalize the path before invoking the process; relative override works from caller directory.
engine="$(cd -- "$(dirname -- "$engine")" && pwd -P)/$(basename -- "$engine")"
printf 'Godot: %s\nVersion: %s\nProject: %s\n' "$engine" "$("$engine" --version)" "$project"
case "$mode" in
    --diagnose) exit 0 ;;
    --range-test)
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://tests/keyboard.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/check.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/foundation_test.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/perception_test.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/navigation_test.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/prop_test.gd
        "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/sweep_test.gd
        exec "$engine" --headless --fixed-fps 60 --path "$project" --script res://range/circuit.gd ;;
    --test) exec "$engine" --headless --path "$project" --script res://tests/smoke.gd ;;
    --import) exec "$engine" --headless --path "$project" --editor --import --quit ;;
esac

# Optional explicit PRIME offload; preserve any pre-existing system graphics preferences by default.
case "${DEAD_SIGNAL_GPU:-system}" in
    system) ;;
    nvidia) export __NV_PRIME_RENDER_OFFLOAD=1 __GLX_VENDOR_LIBRARY_NAME=nvidia ;;
    *) echo 'DEAD_SIGNAL_GPU must be system or nvidia' >&2; exit 2 ;;
esac
root="${DEAD_SIGNAL_ROOT:-$project}"
if [[ -z "${GLOCK_WAV:-}" ]]; then
    if [[ -f "$root/.local-assets/sidearm.wav" ]]; then
        export GLOCK_WAV="$root/.local-assets/sidearm.wav"
    elif wav="$(bash "$project/find-glock.sh" "$root" 8fc44253874bd20bba7b522001c5696d361d7bae sidearm.wav)"; then
        export GLOCK_WAV="$wav"
    fi
fi
echo "Pistol audio: ${GLOCK_WAV:-synthesized}"
export DEAD_SIGNAL_LOGS="$root/logs"
if [[ "$mode" == --range || "$mode" == play ]]; then
    if [[ -z "${GLOCK_GLB:-}" ]]; then
        if model="$(bash "$project/find-glock.sh" "$root" f51b1442d83d1680d2c074f04a6495c0fe664ba3 glock.glb)"; then
            export GLOCK_GLB="$model"
            echo 'Glock: original file located and verified'
        else
            echo 'Original Glock unavailable. Using training pistol. Set GLOCK_GLB or ZOMBIE_SURVIVAL_DIR.' >&2
        fi
    else
        export GLOCK_GLB="$(realpath -m -- "$GLOCK_GLB")"
    fi
fi
if [[ "$mode" == --range || "$mode" == play ]]; then exec "$engine" --path "$project" res://range/bay.tscn; fi
exec "$engine" --path "$project"
