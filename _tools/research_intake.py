#!/usr/bin/env python3
"""Deterministic research source identity and index validation. No writes, no network."""
import argparse
import hashlib
import json
import re
from pathlib import Path
from urllib.parse import parse_qs, urlparse

ROOT = Path(__file__).resolve().parent.parent
INDEX = ROOT / "research/source-index.json"

def youtube_id(url):
    if not url:
        return None
    p = urlparse(url)
    if p.scheme not in {"http", "https"}:
        return None
    host = (p.hostname or "").lower()
    parts = p.path.strip("/").split("/")
    if host == "youtu.be":
        value = parts[0]
    elif host in {"youtube.com", "www.youtube.com", "m.youtube.com"}:
        value = (parse_qs(p.query).get("v", [""])[0] if p.path == "/watch"
                 else parts[1] if len(parts) > 1 and parts[0] in {"shorts", "live", "embed"} else "")
    else:
        return None
    return value if re.fullmatch(r"[A-Za-z0-9_-]{11}", value) else None

def load_index(root=ROOT):
    data = json.loads((root / "research/source-index.json").read_text(encoding="utf-8"))
    if data.get("schema_version") != 1 or not isinstance(data.get("sources"), list):
        raise ValueError("Unexpected source index schema")
    seen, hashes = set(), set()
    for s in data["sources"]:
        if not isinstance(s, dict):
            raise ValueError("Source entry must be an object")
        sid = s.get("id", "")
        if not re.fullmatch(r"R\d{3,}", sid) or sid in seen:
            raise ValueError("Invalid or duplicated source ID: " + sid)
        seen.add(sid)
        h = s.get("sha256")
        if h is not None:
            if not isinstance(h, str) or not re.fullmatch(r"[0-9a-f]{64}", h) or h in hashes:
                raise ValueError("Invalid or duplicate source hash: " + sid)
            hashes.add(h)
        elif not s.get("fingerprint_unavailable_reason"):
            raise ValueError("Missing fingerprint reason: " + sid)
        if not all(s.get(k) for k in ("title", "access", "redistribution", "status", "record")):
            raise ValueError("Incomplete source metadata: " + sid)
        rec = (root / s["record"]).resolve()
        if not rec.is_relative_to(root / "research") or not rec.is_file():
            raise ValueError("Missing or invalid derived source record: " + sid)
    return data["sources"]

def identify(path, url, sources):
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    exact = [s["id"] for s in sources if s.get("sha256") == digest]
    video = youtube_id(url)
    related = [s["id"] for s in sources if video and youtube_id(s.get("url")) == video]
    next_id = f"R{max((int(s['id'][1:]) for s in sources), default=0) + 1:03d}"
    return {"sha256": digest, "youtube_video_id": video, "exact_matches": exact,
            "same_video_review": related,
            "status": "EXACT_DUPLICATE" if exact else "POSSIBLE_REVISION" if related else "NO_EXACT_MATCH",
            "candidate_next_id": None if exact or related else next_id,
            "note": "Read-only suggestion. Re-read index before registering; semantic duplicates require review."}

def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("validate")
    i = sub.add_parser("identify")
    i.add_argument("path", type=Path)
    i.add_argument("--url")
    args = p.parse_args()
    try:
        sources = load_index()
        if args.cmd == "validate":
            print(f"PASS: {len(sources)} source records; unique IDs and known hashes; record paths resolve")
        else:
            print(json.dumps(identify(args.path, args.url, sources), indent=2))
    except (OSError, ValueError, TypeError, KeyError) as e:
        p.exit(1, f"FAIL: {e}\n")
if __name__ == "__main__":
    main()
