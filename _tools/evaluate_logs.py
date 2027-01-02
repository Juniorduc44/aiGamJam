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

import playtest_progress as progress

ROOT = Path(__file__).resolve().parents[1]
LIMIT = 32 * 1024 * 1024


class Invalid(ValueError):
    pass


def require(condition, reason):
    if not condition:
        raise Invalid(reason)


F01 = ("standing stop", "back up", "toggle crouch", "enter low", "blocked rise",
       "switch view", "reverse out", "stand clear", "crouch before reset",
       "reset standing", "third-person stop", "crouch", "pause", "resume",
       "third-person entry", "two blocked rises", "leave low", "rise clear",
       "walk through high")


def check_clearance(events, metrics, findings):
    starts = [i for i, event in enumerate(events) if event["type"] == "f01_start"]
    if not starts:
        return  # Pre-F01 exports remain valid.
    # Preserve independent evidence across retries, including older exports.
    rows = [e for e in events if e.get("drill") == 4]
    poses = [e["data"] for e in rows if e["type"] == "pose"]
    attempts = [e["data"] for e in rows if e["type"] == "stance"]
    metrics.update(F01_attempts=len(starts),
                   F01_best=max((e["data"]["step"] for e in rows if e["type"] == "f01_step"), default=0),
                   F01_blocked=sum(a["blocked"] and a["before"] == a["after"] for a in attempts),
                   F01_under_roof=any(p["low"] and abs(p["x"])<1.4 and 1.35<p["z"]<4.65 for p in poses),
                   F01_long_hold=any(e["type"] == "c_release" and e["data"]["duration"]>=500 for e in rows),
                   F01_pause_low=any(e["type"] == "f01_pause" and e["data"]["low"] and e["data"]["paused"] for e in rows))
    for start, end in zip(starts, starts[1:] + [len(events)]):
        step = clearance_attempt(events[start:end])
    metrics["F01_steps"] = f"{step}/{len(F01)}"
    findings.append("PASS — F01 recorded sequence" if step == len(F01)
                    else f"NOT_TESTED — F01 next step {step+1} {F01[step]}")


def clearance_attempt(events):
    step = 0
    recent = []
    for e in events:
        if e["drill"] != 4:
            break
        kind, d = e["type"], e["data"]
        if kind == "stance":
            before, after = d["before"], d["after"]
            if d["blocked"]:
                require(before == after and after["low"], "Blocked rise changed pose or ammo")
            else:
                require(before["low"] != after["low"] and before["feet"] == after["feet"],
                        "Stance did not toggle in place")
        if kind != "f01_step":
            if kind in ("stance", "f01_pause", "reset", "c_release", "input"):
                recent.append(e)
            continue
        step += 1
        require(step <= len(F01) and d["step"] == step, "F01 steps out of sequence")
        low = step in (3, 4, 5, 6, 7, 9, 12, 13, 14, 15, 16, 17)
        view = 1 if step <= 5 else 3
        label = f"F01 {step} {F01[step-1]}"
        require(d["low"] == low and d["view"] == view, label + " pose or camera")
        eye = (.96 if view == 1 else 1.13) if low else (1.53 if view == 1 else 1.88)
        require(all(abs(d[k] - value) < .001 for k, value in (
            ("height", 1.4 if low else 1.75), ("eye", eye), ("shot_y", .86 if low else 1.43))),
            label + " wrong heights")
        z = d["z"]
        if step in (1, 11):
            require(5 < z < 5.4, label + " missing stop")
        if step in (4, 5, 6, 15, 16):
            require(1.35 < z < 4.65 and abs(d["x"]) < 1.45, label + " outside tunnel")
        if step in (2, 7, 8, 9):
            require(z >= 6.2, label + " short retreat")
        if step in (17, 18, 19):
            require(abs(d["x"]) < 1.3 and z < (-2.7 if step == 19 else .55), label + " position")
        def records(tag):
            return [r for r in recent if r["type"] == tag]
        if step == 3:
            require(any(r["data"]["duration"] >= 0 for r in records("c_release")), label)
        if step in (5, 16):
            times = [r["ms"] for r in records("stance") if r["data"]["blocked"]]
            require(bool(times) if step == 5 else len(times) >= 2 and times[-1]-times[-2] <= 600, label)
        if step == 6:
            require(any(r["data"]["action"] == "switch_view" and r["data"]["held"]
                        for r in records("input")), label)
        if step == 10:
            require(records("reset") and abs(z-8) < .01, label)
        if step in (13, 14):
            require(any(r["data"]["paused"] == (step == 13) for r in records("f01_pause")), label)
        recent.clear()
    return step


CRAWL = list(progress.CRAWL)


def check_crawl(events, metrics, findings):
    done = set()
    started = entered = moving = False
    request = None
    for e in events:
        if e.get("drill") != 5:
            continue
        kind, d = e["type"], e["data"]
        if kind == "crawl_reset":
            moving = d["pose"]["prone"] and d["speed"] > .2
        if kind == "crawl_start":
            started, entered, request = True, False, None
            require(not d["prone"] and not d["low"] and d["z"] == 8, "Bad crawl spawn")
        if kind == "crawl_request":
            request = d
            a, b = d["before"], d["after"]
            if d["allowed"]:
                require((b["prone"], b["low"]) == (d["target"] == "flat", d["target"] == "low")
                        and a["feet"] == b["feet"], "Unexpected posture after transition")
                if b["prone"]:
                    entered = False
            else:
                require(a == b, "Obstruction changed posture or equipment")
        if kind != "crawl_check":
            continue
        task = d["task"]
        require(started and task in CRAWL, "Unknown crawl check")
        prone = task not in ("flat_low", "stand", "reset")
        require(d["prone"] == prone and d["low"] == (task == "flat_low"), "Wrong pose for " + task)
        if prone:
            require(abs(d["height"]-.54)<.001 and abs(d["shot_y"]-.30)<.001, "Wrong prone height")
        dx, dz = d["travel"]
        under = abs(d["x"]) < 1.45 and 1.35 < d["z"] < 4.65
        checks = {"left": dx < -.25, "right": dx > .25, "back": dz > .25,
                  "turn": abs(d["turn"]) > .08, "view": d["view"] != d["start_view"],
                  "enter": under, "exit": entered and d["z"] < -.1 and abs(d["x"]) < 1.4,
                  "reset": moving and d["z"] == 8}
        if task in checks:
            require(checks[task], "Missing evidence for " + task)
        else:
            target = {"stand_flat":"flat", "low_flat":"flat", "flat_low":"low",
                      "deny_low":"low", "deny_up":"stand", "stand":"stand"}[task]
            denied = task.startswith("deny")
            require(request and request["target"] == target and request["allowed"] != denied
                    and (not denied or under), "Missing transition for " + task)
            old = request["before"]
            require(old["prone"] if target != "flat" else old["low"] == (task == "low_flat"),
                    "Wrong starting pose for " + task)
        done.add(task)
        if task == "enter":
            entered = True
    if started:
        metrics["F02_checks"] = f"{len(done)}/{len(CRAWL)}"
        metrics["F02_observed"] = sorted(done)
        missing = [name for name in CRAWL if name not in done]
        findings.append("NOT_TESTED — F02 " + ", ".join(missing) if missing else "PASS — F02 recorded actions")


def check_trials(events, lives, metrics):
    """Reconcile only instrumented range versions. Partial runs are valid."""
    threats, finished, carrying = {}, set(), {}
    senses = Counter()
    navigation = Counter()
    latest_plan = {}
    stalls = set()
    received = drops = transfers = evaded = 0
    visited = set()
    for e in events:
        kind, d = e["type"], e["data"]
        run = e.get("drill_id")
        if kind == "life":
            visited.add(e["drill"])
        if kind == "route" and "mode" in d:
            actor = (run, d["id"])
            mode = d["mode"]
            require(mode in ("grid", "direct", "unreachable") and
                    (d["via"] is None) == (mode == "unreachable"), "Invalid navigation waypoint")
            require(d["plan"] > latest_plan.get(actor, 0), "Repeated navigation plan")
            latest_plan[actor] = d["plan"]
            navigation[mode] += 1
        if kind == "navigation":
            actor = (run, d["id"])
            require(actor in latest_plan and latest_plan[actor] == d["plan"] and d["attempt"] > 0,
                    "Navigation event without matching plan")
            outcome = d["outcome"]
            require(outcome in ("stalled", "resumed"), "Unexpected navigation outcome")
            if outcome == "stalled":
                stalls.add(actor)
            else:
                require(actor in stalls, "Movement resumed without a recorded stall")
                stalls.remove(actor)
            navigation[outcome] += 1
        if kind == "actor" and d.get("kind") == "infected" and "perception" in d:
            require(0 <= d["awareness"] <= 1, "Invalid awareness")
            if d["part"]:
                senses["visible_samples"] += 1
                senses["corner_samples"] += int(d["corner"] >= 0)
            if d["cue"] == "shadow":
                require(not d["part"] and d["perception"] != "alert", "Shadow granted direct detection")
                senses["shadow_samples"] += 1
            if d["locked"] and not d["part"]:
                senses["remembered_samples"] += 1
        if kind == "heard" and "base" in d:
            expected = d["base"] * (0.68 if d["covered"] else 1)
            require(math.isclose(d["radius"], expected, abs_tol=0.0001), "Incorrect hearing attenuation")
            senses["covered_sounds" if d["covered"] else "clear_sounds"] += 1
        if kind == "windup":
            if "distance" in d:
                require(0 <= d["distance"] <= 0.850001 and d.get("visible") and d.get("awareness") == 1,
                        "Strike started without confirmed close sight")
                senses["verified_windups"] += 1
            require(d["target"] == lives[run] and d["strike"] not in threats,
                    "Wrong life or duplicate windup")
            threats[d["strike"]] = (run, d["source"], d.get("low",False))
        if kind in ("evaded", "incoming"):
            key = d["strike"]
            require(threats.get(key) == (run, d["source"], d.get("low",False)) and key not in finished,
                    "Unmatched or repeated strike")
            finished.add(key)
            if kind == "incoming":
                require(d["victim"] == lives[run] and d["drill"] == run and d["region"]
                        and 0 < d["damage"] == min(15, d["before"])
                        and d["after"] == d["before"] - d["damage"], "Incoming HP mismatch")
                received += 1
            else:
                evaded += 1
        if kind == "object":
            require(d["after"] - d["before"] == d["added"] and 0 <= d["added"] <= 6
                    and 0 <= d["after"] <= 72, "Invalid pickup transfer")
            if not d["accepted"]:
                require(not d["added"], "Denied pickup added ammunition")
            elif d["action"] == "drop":
                require(carrying.pop(run, None) == d["id"] and not d["added"], "Invalid drop")
                drops += 1
            else:
                require(d["action"] == "take" and run not in carrying and d["id"], "Duplicate pickup")
                carrying[run] = d["id"]
                transfers += d["added"]
                require(transfers <= 6, "Pack refilled on reset")
        if kind == "posture" and not d["allowed"]:
            require(d["before"] == d["after"], "Blocked stance changed state")
    presentations = [e["data"] for e in events if e["type"] == "presentation"]
    if presentations:
        sounds = Counter(e["data"]["cue"] for e in events if e["type"] == "audio")
        live = [e["data"] for e in events if e["type"] == "shot"]
        dry = sum(e["type"] == "rejected" and e["data"]["rejected"].startswith("Empty") for e in events)
        require(sounds["shot"] == len(live) and sounds["dry"] == dry, "Shot or dry audio mismatch")
        for shot in live:
            require(shot["locked"] is (shot["ammo_after"] == 0), "Empty lock mismatch")
            if "ammo_before" in shot:
                require(shot["ammo_before"] - shot["ammo_after"] == 1, "Shot balance mismatch")
        for e in events:
            if e["type"] == "reload_finish" and "before" in e["data"]:
                d = e["data"]
                require(0 < d["loaded"] == d["after"] - d["before"] and d["after"] <= 12
                        and d["reserve"] >= 0, "Invalid reload transfer")
        metrics.update(compact=any(d["compact"] for d in presentations),
                       aim_sampled=any(d["aim"] > .95 for d in presentations),
                       aimed_shots=sum(d["aimed"] for d in live),
                       last_rounds=sum(d["locked"] for d in live), dry_clicks=dry,
                       interrupted_reloads=sum(e["type"] == "reload_cancelled" or
                           (e["type"] == "reset" and e["data"].get("reload_cancelled", False)) for e in events),
                       mechanical_audio={key: sounds[key] for key in ("cycle","catch","mag","seat","lock")})
    if navigation:
        metrics["navigation"] = dict(navigation)
    if senses:
        metrics["perception"] = dict(senses)
    metrics.update(drills=sorted(visited), windups=len(threats), evaded=evaded,
                   landed=received, drops=drops, pack_rounds=transfers)
    for tag in ("posture", "jump", "dash", "object", "route", "gate", "footfall"):
        metrics[tag] = sum(e["type"] == tag for e in events)


def check_range(events, state, archive, metrics, findings):
    actions = [e for e in events if e["type"] in ("shot", "rejected")]
    incoming = [e["data"] for e in events if e["type"] == "incoming"]
    require(json.loads(archive.read("interactions.json")) == [e["data"] for e in actions],
            "Interaction history differs from timeline")
    require(json.loads(archive.read("incoming.json")) == incoming,
            "Incoming history differs from timeline")
    lives = {e["drill_id"]: e["data"]["id"] for e in events if e["type"] == "life"}
    if lives:
        check_trials(events, lives, metrics)
        require(len(set(lives.values())) == len(lives) and lives[state["drill_id"]] == state["player"],
                "Stale player life")
    drills = Counter()
    victims = set()
    kills = Counter()
    hits = shots = 0
    reasons = Counter()
    for press, event in enumerate(actions, 1):
        d = event["data"]
        where = f"Event {event['seq']}"
        require(d["press"] == press and d["drill"] == event["drill_id"]
                and d["source"] == (lives[d["drill"]] if lives else state["player"]), where + " inconsistent press or identity")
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
    check_clearance(events, metrics, findings)
    check_crawl(events, metrics, findings)
    if ("F01_steps" in metrics or "F02_checks" in metrics) and not actions:
        return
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
                    origin=progress.origin(events[0]["data"]),
                    actions=progress.actions(events, metrics) if mode == "range" else {},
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
    report = dict(archives=len(paths), sessions=list(latest.values()), failures=failures)
    report["progress"] = progress.combine(report["sessions"])
    trials = [r["metrics"]["F02_observed"] for r in latest.values() if "F02_observed" in r["metrics"] and r["origin"] != "automation"]
    if len(trials) > 1:
        report["F02_missing_across_sessions"] = sorted(set(CRAWL).difference(*trials))
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", nargs="?", type=Path, default=ROOT / "logs")
    parser.add_argument("--json", action="store_true")
    parser.add_argument("--progress", action="store_true", help="Refresh playtest-progress.md in a private log directory")
    parser.add_argument("--quiet", action="store_true", help="Suppress session details for automatic F8 checks")
    args = parser.parse_args()
    if args.progress and not args.source.is_dir():
        parser.error("--progress needs a directory of cumulative exports")
    def read_reports():
        paths = ([args.source] if args.source.is_file() else
                 sorted(p for p in args.source.glob("*.zip") if p.is_file()))
        return paths, scan(paths)

    if args.progress:
        # Serialize the scan as well as the rename for rapidly repeated F8 saves.
        with (args.source / ".progress.lock").open("a") as lock:
            if sys.platform.startswith("linux"):
                import fcntl
                fcntl.flock(lock, fcntl.LOCK_EX)
            paths, report = read_reports()
            progress.write(args.source, report)
    else:
        paths, report = read_reports()
    if args.quiet:
        if report["failures"]:
            print("Review excluded F8 reports in playtest-progress.md", file=sys.stderr)
    elif args.json:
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
        if "F02_missing_across_sessions" in report:
            print("F02 missing across sessions (independent evidence)", report["F02_missing_across_sessions"])
        if args.progress:
            print(f"Player checklist · {len(report['progress']['verified'])} recorded, "
                  f"{len(report['progress']['remaining'])} open · playtest-progress.md")
        if not paths:
            print("NOT_TESTED — Supply an F8 ZIP or directory.")
    return 2 if not paths else int(bool(report["failures"]))


if __name__ == "__main__":
    sys.exit(main())
