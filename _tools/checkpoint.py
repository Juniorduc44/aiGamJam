#!/usr/bin/env python3
"""Record/check an explicit turnover freshness review of the staged Git snapshot."""
import argparse
import hashlib
import json
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RECEIPT = "turnover/checkpoint.json"
TURNOVER = "turnover/current.md"
KINDS = {"material", "nonmaterial", "handoff", "partial"}


def git(root, *args, check=True):
    return subprocess.run(["git", "-C", str(root), *args], capture_output=True, check=check).stdout


def snapshot(root):
    """Hash exact staged path/mode/blob bytes (not machine-dependent timestamps or commit SHA)."""
    entries = []
    for entry in git(root, "ls-files", "--stage", "-z").split(b"\0"):
        if not entry:
            continue
        info, path = entry.split(b"\t", 1)
        mode, oid, stage = info.split()
        if stage != b"0":
            raise ValueError("Unmerged index; resolve conflicts before checkpoint")
        if path == RECEIPT.encode():
            continue
        if mode not in (b"100644", b"100755", b"120000"):
            raise ValueError("Unsupported index entry; review submodules separately")
        entries.append((path, mode, oid))
    # One Git process and bounded reads; hash identical blobs only once.
    digests = {}
    proc = subprocess.Popen(["git", "-C", str(root), "cat-file", "--batch"], stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    try:
        for _, _, oid in entries:
            if oid in digests:
                continue
            proc.stdin.write(oid + b"\n")
            proc.stdin.flush()
            header = proc.stdout.readline().split()
            if len(header) != 3 or header[1] != b"blob":
                raise ValueError("Missing or unsupported Git blob")
            left = int(header[2])
            h = hashlib.sha256()
            while left:
                chunk = proc.stdout.read(min(left, 1024 * 1024))
                if not chunk:
                    raise ValueError("Truncated Git blob")
                h.update(chunk)
                left -= len(chunk)
            if proc.stdout.read(1) != b"\n":
                raise ValueError("Invalid Git blob framing")
            digests[oid] = h.digest()
        proc.stdin.close()
        if proc.wait() != 0:
            raise ValueError("Git blob traversal failed")
    finally:
        if proc.poll() is None:
            proc.kill()
            proc.wait()
        if proc.stdout:
            proc.stdout.close()
        if proc.stderr:
            proc.stderr.close()
        if proc.stdin and not proc.stdin.closed:
            proc.stdin.close()
    fingerprint = hashlib.sha256()
    turnover_hash = None
    for path, mode, oid in sorted(entries):
        fingerprint.update(len(path).to_bytes(8, "big") + path + mode + digests[oid])
        if path == TURNOVER.encode():
            turnover_hash = digests[oid].hex()
    if turnover_hash is None:
        raise ValueError("Missing staged turnover")
    return fingerprint.hexdigest(), turnover_hash


def ensure_staged(root, ignore_receipt=False):
    unstaged = [x for x in git(root, "diff", "--name-only", "-z").split(b"\0") if x]
    untracked = [x for x in git(root, "ls-files", "--others", "--exclude-standard", "-z").split(b"\0") if x]
    paths = [x for x in unstaged + untracked if not (ignore_receipt and x == RECEIPT.encode())]
    if paths:
        raise ValueError("Unstaged/untracked files; review and stage or explicitly ignore before checkpoint: "
                         + ", ".join(x.decode(errors="replace") for x in paths[:15]))


def load_receipt(raw):
    d = json.loads(raw)
    if d.get("schema_version") != 1 or d.get("kind") not in KINDS:
        raise ValueError("Invalid checkpoint receipt format")
    for key in ("snapshot_sha256", "turnover_sha256"):
        v = d.get(key)
        if not isinstance(v, str) or len(v) != 64 or any(c not in "0123456789abcdef" for c in v):
            raise ValueError("Invalid receipt fingerprint")
    if not isinstance(d.get("reason"), str) or not d["reason"].strip():
        raise ValueError("Missing materiality rationale")
    return d


def record(root, kind, reason):
    if kind not in KINDS or not reason.strip():
        raise ValueError("Explicit valid materiality verdict and reason required")
    ensure_staged(root, ignore_receipt=True)
    digest, turnover = snapshot(root)
    old = git(root, "show", "HEAD:" + RECEIPT, check=False)
    if old:
        previous = load_receipt(old)
        if kind != "nonmaterial" and turnover == previous["turnover_sha256"]:
            raise ValueError("Material/partial/handoff checkpoint requires updated turnover")
    elif kind == "nonmaterial":
        raise ValueError("First checkpoint must establish a material/handoff/partial review")
    d = {"schema_version": 1, "kind": kind, "reason": reason.strip(),
         "snapshot_sha256": digest, "turnover_sha256": turnover}
    dest = root / RECEIPT
    dest.parent.mkdir(exist_ok=True)
    if dest.is_symlink() or dest.parent.is_symlink():
        raise ValueError("Unsafe receipt path")
    dest.write_text(json.dumps(d, indent=2) + "\n", encoding="utf-8")
    return d


def check(root):
    ensure_staged(root)
    d = load_receipt(git(root, "show", ":" + RECEIPT))
    actual, turnover = snapshot(root)
    if (actual, turnover) != (d["snapshot_sha256"], d["turnover_sha256"]):
        raise ValueError("Stale receipt: staged content changed; reassess materiality and record again")
    return d


def main():
    p = argparse.ArgumentParser(description=__doc__)
    sub = p.add_subparsers(dest="command", required=True)
    r = sub.add_parser("record")
    r.add_argument("--kind", required=True, choices=sorted(KINDS))
    r.add_argument("--reason", required=True)
    sub.add_parser("check")
    args = p.parse_args()
    try:
        if args.command == "record":
            d = record(ROOT, args.kind, args.reason)
            print("Recorded", d["kind"], "review; stage turnover/checkpoint.json before check")
        else:
            d = check(ROOT)
            print("PASS: staged checkpoint receipt matches content; semantic freshness remains reviewed, not proven (" + d["kind"] + ")")
    except (OSError, ValueError, TypeError, KeyError, subprocess.CalledProcessError) as e:
        print("FAIL: checkpoint:", e, file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
