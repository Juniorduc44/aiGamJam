#!/usr/bin/env bash
# Run a dedicated, authenticated X server for one Godot probe.
set -euo pipefail
cd "$(dirname "$0")/.."
r="$PWD/.verification/graphics"
game="$PWD/experiments/e01-survival-loop/game"
mode=${1:-capture}
case "$mode" in
    capture|input|controls|crawl|clearance|fight|evade|benchmark|prop|mix|perception|navigation|sweep|circuit|vulkan) ;;
    *) echo 'Usage: bash _tools/gpu_lab.sh [capture|input|controls|crawl|clearance|fight|evade|benchmark|prop|mix|perception|navigation|sweep|circuit|vulkan]' >&2; exit 2 ;;
esac
if [[ ! -x "$r/x11/Xvfb" || ! -x "$r/vgl/opt/VirtualGL/bin/vglrun" || ! -f "$r/nvidia/nvidia_icd.json" ]]; then
    echo 'Missing private runtime. See setup/graphics.md.' >&2
    exit 2
fi
driver=$(nvidia-smi --query-gpu=driver_version --format=csv,noheader -i 0)
[[ -f "$r/lib/libEGL_nvidia.so.$driver" ]] || { echo "Driver mismatch: $driver" >&2; exit 2; }
umask 077
out=$(mktemp -d "$r/$mode.XXXXXXXX")
echo "Evidence $out"
export DISPLAY=:$((1000 + RANDOM)) XAUTHORITY="$out/auth"
export PATH="$r/x11/usr/bin:$PATH" XKB_CONFIG_ROOT="$r/x11/usr/share/X11/xkb"
export LD_LIBRARY_PATH="$r/lib:$r/vgl/usr/lib:$r/x11/usr/lib/x86_64-linux-gnu${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export __EGL_VENDOR_LIBRARY_FILENAMES="$r/nvidia/10_nvidia.json" VK_DRIVER_FILES="$r/nvidia/nvidia_icd.json"
unset LIBGL_ALWAYS_SOFTWARE
touch "$XAUTHORITY"
xauth add "$DISPLAY" . "$(mcookie)"
(cd "$r/x11"; exec ./Xvfb "$DISPLAY" -auth "$XAUTHORITY" -nolisten tcp -xkbdir "$XKB_CONFIG_ROOT" -screen 0 1280x720x24) >"$out/display.log" 2>&1 &
server=$!
cleanup() {
    if [[ -n "${child:-}" ]]; then kill "$child" 2>/dev/null || true; wait "$child" || true; fi
    kill "$server" 2>/dev/null || true
    wait "$server" || true
    rm -f "$XAUTHORITY"
}
trap cleanup EXIT
for i in {1..50}; do
    if ! kill -0 "$server" 2>/dev/null; then cat "$out/display.log"; exit 1; fi
    if xdotool getdisplaygeometry >/dev/null 2>&1; then break; fi
    sleep .1
done
[[ "$(xdotool getdisplaygeometry)" == '1280 720' ]]
export DEAD_SIGNAL_AUTOMATED=1
export RANGE_FRAMES="$out" E01_FRAMES="$out" DEAD_SIGNAL_LOGS="$out"
if [[ -z "${GLOCK_GLB:-}" && -f "$PWD/.local-assets/avigora.glb" ]]; then
    export GLOCK_GLB="$PWD/.local-assets/avigora.glb"
fi
engine=("${GODOT_BIN:-godot}" --path "$game" --display-driver x11 --audio-driver Dummy --disable-vsync)
cmd=("$r/vgl/opt/VirtualGL/bin/vglrun" -d egl0 -c proxy "${engine[@]}")
case "$mode" in
    vulkan) cmd=("${engine[@]}" --rendering-method mobile --rendering-driver vulkan) ;;
esac
log="$out/run.log"
case "$mode" in
    input|controls|crawl|clearance)
        "${cmd[@]}" res://range/bay.tscn >"$log" 2>&1 &
        child=$!
        window=$(timeout 15 xdotool search --sync --onlyvisible --pid "$child" | tail -1)
        xdotool windowfocus "$window"
        sleep 2
        if [[ "$mode" == controls ]]; then
            xdotool mousedown 3
            sleep .45
            xdotool click 1
            xdotool mouseup 3
            sleep .3
            for key in r f f 6 c z v h h 7 e g 9 b n 8; do
                xdotool key "$key"
                sleep .18
            done
            sleep 7
            xdotool key 0
            sleep .25
        elif [[ "$mode" == clearance || "$mode" == crawl ]]; then
            tap_key() { xdotool key "$1"; sleep .2; }
            hold_key() { xdotool keydown "$1"; sleep "$2"; xdotool keyup "$1"; sleep .2; }
            if [[ "$mode" == crawl ]]; then
                tap_key 5; tap_key z; tap_key c; tap_key z
                hold_key a .45
                xdotool mousemove_relative -- 55 0
                sleep .2
                xdotool mousemove_relative -- -55 0
                sleep .2
                hold_key d .45; hold_key s .35; tap_key v
                hold_key w 3.7; tap_key c; tap_key z
                hold_key w 2.9; tap_key z; tap_key z
                xdotool keydown w; sleep .4; tap_key t; xdotool keyup w
            else
                tap_key 4
                hold_key w .85; hold_key s .32; tap_key c
                hold_key w 1.8; tap_key c; tap_key v; hold_key s 1.48
                tap_key c; tap_key c; tap_key t
                hold_key w .9; tap_key c; tap_key Escape; tap_key Escape
                hold_key w 1.1; tap_key c; tap_key c
                hold_key w 2.1; tap_key c; hold_key w .8
            fi
        else
            xdotool click --repeat 2 --delay 80 1
            sleep .5
            xdotool mousemove_relative -- 270 0
            sleep .4
            xdotool click 1
            xdotool key v
            xdotool keydown w
            sleep .5
            xdotool keyup w
        fi
        xdotool key F8
        for i in {1..50}; do compgen -G "$out/*.zip" >/dev/null && break; sleep .1; done
        cat "$log"
        python3 _tools/evaluate_logs.py "$out" | tee "$out/evaluation.txt"
        if [[ "$mode" == controls ]]; then
            for check in "aimed_shots 1" "interrupted_reloads 1" "landed 1" "drops 1" "posture 2" "gate 1" "drills [0, 1, 6, 7, 8, 9]"; do
                grep -Fxq "  $check" "$out/evaluation.txt"
            done
        elif [[ "$mode" == clearance ]]; then
            grep -q "F01_steps 19/19" "$out/evaluation.txt"
        elif [[ "$mode" == crawl ]]; then
            grep -q "F02_checks 14/14" "$out/evaluation.txt"
        else
        python3 - "$out" <<'PY'
import json, pathlib, sys, zipfile
with zipfile.ZipFile(next(pathlib.Path(sys.argv[1]).glob('*.zip'))) as z:
    events = list(map(json.loads, z.open('events.jsonl')))
    a,b,c = json.loads(z.read('interactions.json'))
def data(kind):
    return [e['data'] for e in events if e['type'] == kind]
if not (a.get('region') == 'chest' and a['damage'] == 25 and a['ammo_after'] == 11
        and b.get('rejected') == 'Cooldown' and c.get('result') == 'Surface hit'
        and c['ammo_after'] == 10 and data('state')[-1]['view'] == 3
        and abs(data('movement')[-1]['aim'][0]) > .2
        and data('movement')[-1]['at'][2] < data('movement')[0]['at'][2] - .2):
    sys.exit('Unexpected F00 input, aim, damage, ammunition, camera or movement')
print('PASS: X11 mouse, keyboard, F00 shot sequence, camera and movement')
PY
        fi
        ;;
    mix)
        timeout 25 "${cmd[@]}" --max-fps 60 --script res://range/mix_test.gd 2>&1 | tee "$log"
        grep -q "^MIX PASS" "$log" ;;
    prop)
        timeout 90 "${cmd[@]}" --fixed-fps 60 --script res://range/prop_test.gd 2>&1 | tee "$log"
        grep -q "^Prop checks: .*failures: 0" "$log"
        python3 _tools/evaluate_logs.py "$out" ;;
    navigation)
        timeout 90 "${cmd[@]}" --fixed-fps 60 --script res://range/navigation_test.gd 2>&1 | tee "$log"
        grep -q "^Navigation checks: .*failures: 0" "$log"
        python3 _tools/evaluate_logs.py "$out" ;;
    perception)
        timeout 90 "${cmd[@]}" --fixed-fps 60 --script res://range/perception_test.gd 2>&1 | tee "$log"
        grep -q "^Perception checks: .*failures: 0" "$log" ;;
    sweep)
        timeout 100 "${cmd[@]}" --fixed-fps 60 --script res://range/sweep_test.gd 2>&1 | tee "$log"
        grep -q '^Sweep checks: .*failures: 0' "$log"
        python3 _tools/evaluate_logs.py "$out" --json >"$out/sweep.json"
        python3 - "$out/sweep.json" <<'PY'
import json, sys
report = json.load(open(sys.argv[1]))
actions = report["sessions"][0]["actions"]
if report["progress"]["verified"] or not {"duck","low_hit","low_escape"} <= actions.keys():
    sys.exit("Missing linked sweep evidence or lab session credited to player")
PY
        ;;
    circuit)
        for cap in 30 60 120; do
            timeout 130 "${cmd[@]}" --max-fps "$cap" --script res://range/circuit.gd 2>&1 | tee -a "$log"
        done
        python3 - "$log" <<'PY'
import math, re, sys
from pathlib import Path

lines = Path(sys.argv[1]).read_text().splitlines()
if sum(line.startswith('Circuit checks: ') and line.endswith('failures: 0') for line in lines) != 3:
    sys.exit('Missing successful circuit suite')
routes = [line for line in lines if line.startswith('ROUTE ')]
for armed in ('true', 'false'):
    trials = [line for line in routes if line.startswith('ROUTE armed=' + armed + ' ')]
    if len(trials) != 9:
        sys.exit('Missing circuit repeats')
    positions = []
    for line in trials:
        point = re.search(r'"end": \((.*?)\)', line).group(1)
        positions.append(tuple(map(float, point.split(','))))
    if (len({line.split('"tick": ')[1] for line in trials}) != 1
            or any(math.dist(p, positions[0]) > .10 for p in positions)):
        sys.exit('Circuit outcome changed with render cap')
print('PASS: 18 matched circuit trials')
PY
        python3 _tools/evaluate_logs.py "$out" ;;
    benchmark)
        timeout 260 "${cmd[@]}" --script "$PWD/_tools/range_benchmark.gd" 2>&1 | tee "$log"
        grep -q '^TRIAL 3 ' "$log" ;;
    fight|evade)
        timeout 100 "${cmd[@]}" --fixed-fps 20 --script "$game/../capture.gd" -- "--$mode" 2>&1 | tee "$log"
        grep -q 'won cells=3' "$log" ;;
    capture|vulkan)
        timeout 60 "${cmd[@]}" --fixed-fps 20 --script res://range/capture.gd 2>&1 | tee "$log"
        [[ -s "$out/anatomy.png" && -s "$out/listeners.png" ]] ;;
esac
if grep -Eq 'ERROR:|llvmpipe|softpipe' "$log" || ! grep -Eq 'Using Device.*NVIDIA' "$log"; then
    echo "Renderer check failed. Inspect $log" >&2
    exit 1
fi
if [[ "$mode" == vulkan ]]; then grep -q '^Vulkan .*Using Device' "$log"; fi
echo "PASS: $mode on NVIDIA"
