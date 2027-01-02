"""Check one browser run against its own targets and local evidence. No browser required."""
import argparse
import json
import math
from pathlib import Path

CORE = ("render", "input", "console")
OPTIONAL = ("freeze", "ai", "animation", "audio")
EXIT = {"PASS": 0, "FAIL": 1, "INVALID": 2, "NOT_TESTED": 3}


def text(value):
    return isinstance(value, str) and bool(value.strip())


def positive(value):
    return type(value) in (int, float) and math.isfinite(value) and value > 0


def evidence(record, name):
    """Only local nonempty files under the record's folder qualify."""
    if not text(name) or Path(name).is_absolute() or ".." in Path(name).parts:
        raise ValueError("Evidence must use relative paths beneath the run directory")
    path = (record.parent / name).resolve()
    if record.parent not in path.parents or path == record:
        raise ValueError("Evidence cannot escape the run directory or cite the record itself")
    return path.is_file() and path.stat().st_size > 0


def check_record(run, record):
    record = Path(record).resolve()
    if not isinstance(run, dict):
        raise ValueError("Expected one JSON object")
    target, checks = run.get("target", {}), run.get("checks", {})
    if not isinstance(target, dict) or not isinstance(checks, dict):
        raise ValueError("target and checks must be objects")
    missing, failed, excluded = [], [], {}
    for key in ("build", "scenario", "browser", "renderer", "hardware"):
        if not text(run.get(key)):
            missing.append(key)
    for key in ("foreground", "fixed_resolution"):
        if run.get(key) is not True:
            missing.append(key)
    for key in ("width", "height", "count", "backend"):
        for prefix, source in [("", run), ("target.", target)]:
            v = source.get(key)
            if v is None:
                missing.append(prefix + key)
            elif key == "backend":
                if v not in ("native", "fallback"):
                    raise ValueError(prefix + key + " must be native or fallback")
            elif type(v) is not int or v < (0 if key == "count" else 1):
                raise ValueError("Invalid " + prefix + key)
        if run.get(key) != target.get(key):
            missing.append("target mismatch: " + key)
    if run.get("backend") == "native" and any(
        token in str(run.get("renderer")).lower()
        for token in ("swiftshader", "llvmpipe", "softpipe", "software rasterizer")
    ):
        missing.append("native backend contradicted by renderer")

    for key in ("fps", "min_seconds", "min_frames", "p95_ms", "p99_ms"):
        v = target.get(key)
        if v is None:
            missing.append("target." + key)
        elif not positive(v) or (key == "min_frames" and type(v) is not int):
            raise ValueError("Invalid target." + key)
    if target.get("p95_ms") and target.get("p99_ms") and target["p95_ms"] > target["p99_ms"]:
        raise ValueError("p95_ms cannot exceed p99_ms")

    frames = run.get("frames_ms", [])
    if not isinstance(frames, list) or any(not positive(v) for v in frames):
        raise ValueError("frames_ms must contain finite positive intervals")
    stats = {}
    if not frames:
        missing.append("frames_ms")
    else:
        ordered = sorted(frames)
        n = len(frames)
        elapsed = math.fsum(frames)
        fps = 1000 * n / elapsed
        if not math.isfinite(fps):
            raise ValueError("Frame rate overflow")
        # Nearest rank, with all stalls included. Compare before rounding.
        stats = dict(frames=n, seconds=elapsed / 1000, fps=fps,
                     p95_ms=ordered[math.ceil(.95 * n) - 1],
                     p99_ms=ordered[math.ceil(.99 * n) - 1], max_ms=ordered[-1])
        if n < (target.get("min_frames") or 0):
            missing.append("frame count")
        if stats["seconds"] < (target.get("min_seconds") or 0):
            missing.append("capture duration")
        if not missing:
            if fps < target["fps"]:
                failed.append("fps")
            failed.extend(k for k in ("p95_ms", "p99_ms") if stats[k] > target[k])
    timing = "NOT_TESTED" if missing else ("FAIL" if failed else "PASS")

    for key in sorted(set(CORE + OPTIONAL).union(checks)):
        if key not in checks:
            missing.append("checks." + key)
            continue
        row = checks[key]
        if not text(key) or not isinstance(row, dict) or row.get("status") not in ("N/A", "NOT_TESTED", "PASS", "FAIL"):
            raise ValueError("Invalid check or status for " + key)
        status, reason = row["status"], row.get("reason")
        if status in ("N/A", "NOT_TESTED"):
            if not text(reason) or (status == "N/A" and key in CORE):
                raise ValueError("Skip needs a reason, core checks cannot be N/A: " + key)
            if status == "N/A":
                excluded[key] = reason
            else:
                missing.append(key + ": " + reason)
            continue
        files = row.get("evidence", [])
        if not isinstance(files, list):
            raise ValueError("Expected an evidence array for " + key)
        if not files or not all(evidence(record, name) for name in files):
            missing.append(key + ": evidence missing or empty")
        if status == "FAIL":
            failed.append(key)

    return dict(status="FAIL" if failed else ("NOT_TESTED" if missing else "PASS"),
                build=run.get("build"), backend=run.get("backend"), timing=timing,
                metrics=stats, failed=failed, missing=missing, excluded=excluded)


def unique(pairs):
    obj = dict(pairs)
    if len(obj) != len(pairs):
        raise ValueError("Duplicate JSON field")
    return obj


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("record", type=Path, help="Copy and fill _templates/browser-run.json")
    path = parser.parse_args().record
    try:
        run = json.loads(path.read_text(encoding="utf-8"), object_pairs_hook=unique)
        report = check_record(run, path)
        output = json.dumps(report, indent=2, allow_nan=False)
    except (ValueError, OSError, RuntimeError, OverflowError) as exc:
        report = {"status": "INVALID", "error": str(exc)}
        output = json.dumps(report)
    print(output)
    return EXIT[report["status"]]


if __name__ == "__main__":
    raise SystemExit(main())
