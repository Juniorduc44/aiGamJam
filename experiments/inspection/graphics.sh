#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
if [[ -z "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]]; then
    echo "No graphical session available. Run inside a desktop session or xvfb-run." >&2
    exit 1
fi
mkdir -p logs
export REVIEW_IMAGES="$(mktemp -d "$PWD/logs/review-XXXXXXXX")"
echo "Review output $REVIEW_IMAGES"
timeout 600 "$1" --fixed-fps 60 --path experiments/inspection/game --script res://review_test.gd 2>&1 | tee "$REVIEW_IMAGES/run.log"
cd "$REVIEW_IMAGES"
grep -qx 'REVIEW_FAILURES=0' run.log
if grep -q 'ERROR:' run.log; then exit 1; fi
test "$(find . -name '*.png' | wc -l)" -eq 88
sha256sum *.png >manifest.txt
tar -czf "$REVIEW_IMAGES.tar.gz" -- *.png manifest.txt run.log
echo "88 captures verified by count. Review archive $REVIEW_IMAGES.tar.gz"
