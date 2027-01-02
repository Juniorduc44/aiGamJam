"""Summarize one local browser capture against the proposed reference workload."""
import argparse
import json
import math
from pathlib import Path

TARGET = json.loads((Path(__file__).resolve().parents[1] / "setup/browser-target.json").read_text())


def number(value):
    return type(value) in (int, float) and math.isfinite(value)


def assess(run):
    if not isinstance(run, dict):
        raise ValueError("Expected a JSON object for one continuous run")
    labels = ("build", "scenario", "preset", "browser", "renderer")
    for key in labels:
        if not isinstance(run.get(key), str) or not run[key].strip():
            raise ValueError(f"Missing {key} label")
    for key in ("width", "height"):
        if type(run.get(key)) is not int or run[key] < 1:
            raise ValueError(f"Invalid internal {key}")
    for key in ("target_verified", "foreground", "fixed_resolution"):
        if type(run.get(key)) is not bool:
            raise ValueError(f"Declare {key} as true or false")
    if not number(run.get("warmup_seconds")) or run["warmup_seconds"] < 0:
        raise ValueError("Invalid warmup_seconds")
    frames = run.get("frames_ms")
    if not isinstance(frames, list) or not frames or any(not number(t) or t <= 0 for t in frames):
        raise ValueError("frames_ms must contain positive, finite frame intervals")
    times = sorted(frames)
    elapsed = math.fsum(times)
    fps = 1000 * len(times) / elapsed
    if not math.isfinite(fps):
        raise ValueError("Invalid frame rate")
    # Nearest rank, including stalls. Use full precision for all comparisons.
    def percentile(p):
        return times[math.ceil(p * len(times) / 100) - 1]

    stats = {"average_fps": fps, "p50_ms": percentile(50), "p95_ms": percentile(95),
             "p99_ms": percentile(99), "max_frame_ms": times[-1]}
    reasons = [k for k in ("target_verified", "foreground", "fixed_resolution") if not run[k]]
    if any(run[k] != TARGET[k] for k in ("width", "height")):
        reasons.append("resolution")
    if run["warmup_seconds"] < TARGET["min_warmup_seconds"]:
        reasons.append("warmup")
    if elapsed + 1e-6 < 1000 * TARGET["min_capture_seconds"]:
        reasons.append("duration")
    misses = [k for k in ("p95_ms", "p99_ms", "max_frame_ms") if stats[k] > TARGET[k]]
    if fps < TARGET["target_fps"] - TARGET["average_fps_tolerance"]:
        misses.append("average_fps")
    return {
        **{k: run[k] for k in labels + ("width", "height")},
        "frames": len(times), "seconds": round(elapsed / 1000, 3),
        **{k: round(v, 3) for k, v in stats.items()},
        "ineligible": reasons, "missed": misses,
        "timing_only": "INCOMPARABLE" if reasons else ("MISSED" if misses else "MET"),
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("capture", type=Path)
    args = parser.parse_args()
    try:
        result = assess(json.loads(args.capture.read_text(encoding="utf-8")))
    except (OSError, ValueError, OverflowError) as error:
        parser.error(str(error))
    print(json.dumps(result, indent=2, allow_nan=False))
    return {"MET": 0, "MISSED": 1, "INCOMPARABLE": 3}[result["timing_only"]]


if __name__ == "__main__":
    raise SystemExit(main())
