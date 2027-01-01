"""Read local Dead Signal F8 snapshots without extracting or modifying them."""
import argparse
from collections import Counter
import json
import math
from pathlib import Path
import re
import sys
import zipfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
LIMIT = 32 * 1024 * 1024


class Invalid(ValueError):
    pass


def require(condition, reason):
    if not condition:
        raise Invalid(reason)


def check_range(events, state, archive, metrics, findings):
    actions = [e for e in events if e["type"] in ("shot", "rejected")]
    incoming = [e["data"] for e in events if e["type"] == "incoming"]
    require(json.loads(archive.read("interactions.json")) == [e["data"] for e in actions],
            "Interaction history differs from timeline")
    require(json.loads(archive.read("incoming.json")) == incoming,
            "Incoming history differs from timeline")
    drills = Counter()
    victims = set()
    kills = Counter()
    hits = shots = 0
    reasons = Counter()
    for press, event in enumerate(actions, 1):
        d = event["data"]
        where = f"Event {event['seq']}"
        require(d["press"] == press and d["drill"] == event["drill_id"]
                and d["source"] == state["player"], where + " inconsistent press or identity")
        if event["type"] == "rejected":
            require("attack" not in d and d["rejected"] in
                    ("Cooldown", "Empty  /  R to reload", "Reloading"), where + " invalid rejection")
            reasons[d["rejected"]] += 1
            continue
        shots += 1
        drills[event["drill"]] += 1
        require(d["attack"] == f"{d['source']}-{shots}" and "rejected" not in d
                and 0 <= d["ammo_after"] < 12, where + " invalid attack ID or magazine")
        if "victim" not in d:
            require("damage" not in d and not d.get("kill"), where + " missing victim")
            continue
        hits += 1
        before, damage, left = d["hp_before"], d["damage"], d["remaining"]
        require(0 <= damage <= before and left >= 0 and
                math.isclose(before - damage, left, abs_tol=0.001), where + " damage mismatch")
        require(d["event"] == d["attack"] + "-impact" and d["victim"]
                and d["kind"] in ("infected", "trainer") and
                d["kill"] is (d["kind"] == "infected" and before > 0 and left == 0),
                where + " invalid impact or kill")
        if d["kill"]:
            target = (d["drill"], d["victim"])
            require(target not in victims, where + " duplicate kill")
            victims.add(target)
            kills[d["drill"]] += 1
    require((state["presses"], state["shots"], state["contacts"], state["kills"]) ==
            (len(actions), shots, hits, kills[state["drill_id"]]), "Range totals mismatch")
    metrics.update(presses=len(actions), shots=shots, hits=hits,
                   accuracy_pct=round(100 * hits / shots, 2) if shots else None,
                   session_kills=sum(kills.values()), current_drill_kills=state["kills"],
                   cooldown=reasons["Cooldown"], empty=reasons["Empty  /  R to reload"],
                   reloading=reasons["Reloading"], incoming=len(incoming),
                   completed_reloads=sum(e["type"] == "reload_finish" for e in events))
    for number, name in enumerate(("Anatomy", "Crossing", "Listeners"), 1):
        metrics[name + "_shots"] = drills[number]
        if not drills[number]:
            findings.append("NOT_TESTED — Fire in " + name + " and export again.")
    if not hits:
        findings.append("NOT_TESTED — Record a contact to check applied damage.")
    if not incoming:
        findings.append("NOT_TESTED — Record an incoming strike in Listeners.")
    if reasons:
        findings.append("OBSERVATION — Compare rejected presses with player feedback.")


def evaluate(path):
    with zipfile.ZipFile(path) as archive:
        names = archive.namelist()
        require(len(names) in (2, 4) and len(names) == len(set(names))
                and sum(f.file_size for f in archive.infolist()) <= LIMIT,
                "Unexpected members, duplicates or over 32 MiB expanded")
        header, count, body = archive.read("summary.txt").decode().split("\n", 2)
        match = re.fullmatch(r"Dead Signal E02\.03\s+([a-f0-9]{20})\s+report ([1-9]\d*)", header)
        require(match, "Unsupported export header or version")
        session, number = match.groups()
        snapshot, counts = body.split("\nEvent counts including rejection reasons\n")
        state = json.loads(snapshot)
        events = [json.loads(row) for row in archive.read("events.jsonl").splitlines()]
        require(events and count.startswith(f"Session through F8, {len(events)} events."),
                "Event total mismatch")
        previous = 0
        totals = Counter()
        final = None
        for seq, e in enumerate(events, 1):
            require(e["seq"] == seq and type(e["ms"]) is int and e["ms"] >= previous
                    and isinstance(e["data"], dict) and isinstance(e["type"], str),
                    f"Invalid sequence, timestamp or payload at row {seq}")
            previous = e["ms"]
            totals[e["data"].get("rejected", e["type"])] += 1
            if e["type"] == "state":
                final = e["data"]
        require(events[0]["type"] == "start" and totals == json.loads(counts),
                "Start or event counts mismatch")
        require(final == state and isinstance(state, dict), "Final state mismatch")
        mode = events[0]["data"]["mode"]
        require(mode in ("range", "extraction") and len(names) == (4 if mode == "range" else 2),
                "Unsupported mode or file set")
        metrics = dict(events=len(events), elapsed_ms=previous)
        findings = []
        if mode == "range":
            check_range(events, state, archive, metrics, findings)
        else:
            shots = [e["data"] for e in events if e["type"] == "shot"]
            require(all(type(d["hit"]) is bool for d in shots), "Invalid extraction shot")
            metrics.update(session_shots=len(shots), session_hits=sum(d["hit"] for d in shots),
                           current_run_shots=state["shots"], current_run_cells=state["cells"],
                           current_run_kills=state["kills"])
            findings.append("NOT_TESTED — Extraction lacks range impact details.")
        return dict(session=session, export=int(number), mode=mode, metrics=metrics,
                    checks="PASS", findings=findings)


def scan(paths):
    latest = {}
    failures = []
    for path in paths:
        try:
            result = evaluate(path)
        except (Invalid, OSError, ValueError, KeyError, TypeError, AttributeError, IndexError,
                RuntimeError, OverflowError, zipfile.BadZipFile, zlib.error, EOFError) as exc:
            failures.append(dict(file=path.name, checks="FAIL",
                                 reason=str(exc) if isinstance(exc, Invalid) else "Unreadable ZIP or malformed data"))
            continue
        key = result["session"]
        if key not in latest or latest[key]["export"] < result["export"]:
            latest[key] = result
    return dict(archives=len(paths), sessions=list(latest.values()), failures=failures)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", nargs="?", type=Path, default=ROOT / "logs")
    parser.add_argument("--json", action="store_true")
    args = parser.parse_args()
    paths = ([args.source] if args.source.is_file() else
             sorted(p for p in args.source.glob("*.zip") if p.is_file()))
    report = scan(paths)
    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(f"{len(paths)} archives, {len(report['sessions'])} sessions (latest valid F8 each)")
        for failure in report["failures"]:
            print("FAIL", repr(failure["file"]), failure["reason"])
        for row in report["sessions"]:
            print(f"PASS E02.03 {row['mode']} {row['session']} export {row['export']} — recorded consistency checks")
            for key, value in row["metrics"].items():
                print(" ", key, value if value is not None else "N/A")
            for finding in row["findings"]:
                print(" ", finding)
        if not paths:
            print("NOT_TESTED — Supply an F8 ZIP or directory.")
    return 2 if not paths else int(bool(report["failures"]))


if __name__ == "__main__":
    sys.exit(main())
