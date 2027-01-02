"""Player actions extracted only after the existing E02.03 archive checks pass."""
from collections import defaultdict
from pathlib import Path
import os
import tempfile

CRAWL = {
    "stand_flat": "Z from standing", "flat_low": "C from prone", "low_flat": "Z from crouch",
    "left": "Crawl left", "right": "Crawl right", "back": "Crawl backward",
    "turn": "Turn near a wall", "view": "V while prone", "enter": "Crawl under orange",
    "deny_low": "Try C under orange", "deny_up": "Try Z under orange while prone",
    "exit": "Crawl past teal", "stand": "Z directly from prone to standing in open space",
    "reset": "T during a moving crawl",
}

# Keys are stable across exports. A tick records one action, never a QA disposition.
GROUPS = {
    "1–3 · F00, F06–08 · Range": {
        "chest": "Hit a fresh Anatomy chest for 25",
        "cooldown": "Try firing again during cooldown",
        "surface": "Fire into a surface",
        "crossing": "Hit a Crossing trainer",
        "depleted": "Hit a depleted trainer for zero damage",
        "missed": "See a Listeners strike resolve without a wound",
        "retire_pair": "Retire two different Listeners in one attempt",
        "listeners": "Have an infected hear a shot in Listeners",
        "dry": "Try firing empty", "reload": "Complete a reload", "copies": "Fire both pistol copies",
    },
    "4 · F01 · Clearance": {
        "stop": "Stop at the standing barrier", "back_up": "Back up to the stripe",
        "under": "Crouch under the roof", "blocked": "Attempt a blocked rise",
        "pause": "Pause while crouched", "hold": "Hold C for half a second",
        "guided": "Finish the optional ordered 19-step guide in one attempt",
    },
    "5 · F02 · Crawl": CRAWL,
    "6 · F03–04 · Course": {
        "crouch": "Change to crouch", "prone": "Go prone", "sprint": "Sprint on the ground",
        "jump": "Jump from the ground", "dash": "Dash", "overlay": "Show H regions", "camera": "Switch camera",
        "wide": "Pass the left opening", "narrow": "Push into the narrow opening",
        "step": "Climb the low step", "high": "Meet the tall step",
        "slope": "Climb the gentle slope", "steep": "Meet the steep slope",
    },
    "7 · F05, F08–09 · Bench": {
        "lip": "Hit the cover lip in shoulder view", "clear": "Land a trainer hit on the bench",
        "take_tag": "Take the tag", "drop_tag": "Drop the tag", "take_ammo": "Take the ammo pack",
        "drop_ammo": "Drop the ammo pack", "recover": "Recover the same dropped item",
        "transfer": "Receive rounds from the pack", "swap": "Use F during reload",
    },
    "8 · F10–13 · Solo": {
        "close": "Close the gate", "call": "Have a call heard behind the closed gate",
        "reopen": "Reopen the gate", "sight": "Be seen", "search": "Break contact until Search",
        "quiet": "Let a search expire", "wound8": "Receive a strike", "dodge8": "Dash during a warning and escape that strike",
        "leg": "Slow one infected with leg hits", "fall": "Land a lethal shot",
        "retry": "Retry after taking a wound",
    },
    "8 or 9 · F12 · Low follow-up": {
        "duck": "Go prone during a high warning and avoid the swing",
        "low_hit": "Receive a low sweep while prone",
        "low_escape": "Move clear of a low sweep while prone",
    },
    "9 · F14 · Pair": {
        "both": "Draw both listeners with one shot", "wound9": "Receive a strike",
        "dodge9": "Dash during a warning and escape that strike", "counter": "Hit the warning actor during windup",
    },
    "0 · F15 · Circuit": {
        "tunnel": "Crawl through the gold tunnel", "tag": "Take the tag", "switch": "Switch camera",
        "cover": "Fire into the lip", "escape": "Dash clear of a strike",
        "armed": "Link tunnel, tag, view, cover shot and escape in one attempt",
        "silent": "Link tunnel, tag, view and escape without firing through reset",
    },
    "Any drill · G01–05 · Compact prop": {
        "aimed": "Fire with sights settled", "last": "Fire the last round",
        "click": "Get a dry click", "cancel": "Swap during reload",
        "refill": "Reload an empty copy", "partial": "Reload a partially full copy",
        **{f"{pose}_{view}": f"Fire {pose} in {label} person" for pose in ("standing", "crouched", "prone")
           for view, label in [(1, "first"), (3, "third")]},
    },
}


def origin(start):
    # Older reports have no source field. Keep legacy dummy/headless replays out.
    if start.get("automated") is True or ("automated" not in start and start.get("audio") == "Dummy"):
        return "automation"
    return "player" if start.get("automated") is False else "legacy"


def actions(events, metrics):
    """Return the first supporting sequence for each action in one session."""
    found = {}
    attempts = defaultdict(list)
    copies = set()
    poses = {}
    retired = defaultdict(set)
    compact = any(e["type"] == "presentation" and e["data"]["compact"] for e in events)
    for e in events:
        kind, d = e["type"], e["data"]
        drill = e.get("drill")
        seq = e["seq"]
        run = e.get("drill_id")
        if run:
            attempts[run].append(e)
            if kind in ("pose", "posture", "stance", "crawl_request"):
                pose = d if kind == "pose" else d.get("after", {})
                if "prone" in pose and "low" in pose:
                    poses[run] = "prone" if pose["prone"] else "crouched" if pose["low"] else "standing"
            if drill == 3 and kind == "evaded" and metrics.get("evaded"):
                found.setdefault("missed", seq)
        if kind == "shot":
            if drill == 1 and d.get("region") == "chest" and d.get("hp_before") == 100 and d.get("damage") == 25:
                found.setdefault("chest", seq)
            if drill in (1,2) and d.get("kind") == "trainer" and d.get("hp_before") == 0 and d.get("damage") == 0:
                found.setdefault("depleted", seq)
            if drill == 3 and run and d.get("kill"):
                retired[run].add(d["victim"])
                if len(retired[run]) == 2:
                    found.setdefault("retire_pair", seq)
            if drill == 2 and d.get("kind") == "trainer":
                found.setdefault("crossing", seq)
            if d.get("result") == "Surface hit":
                found.setdefault("surface", seq)
            if d.get("item"):
                copies.add(d["item"])
                if len(copies) >= 2:
                    found.setdefault("copies", seq)
            if compact:
                if d.get("aimed"):
                    found.setdefault("aimed", seq)
                if d.get("locked"):
                    found.setdefault("last", seq)
                stance = d.get("stance", poses.get(run))
                if stance in ("standing", "crouched", "prone") and d.get("view") in (1, 3):
                    found.setdefault(f"{stance}_{d['view']}", seq)
        if kind == "rejected":
            if d["rejected"] == "Cooldown":
                found.setdefault("cooldown", seq)
            elif d["rejected"].startswith("Empty"):
                found.setdefault("dry", seq)
                if compact and metrics.get("dry_clicks"):
                    found.setdefault("click", seq)
        if kind == "reload_finish" and d.get("loaded", 0) > 0:
            found.setdefault("reload", seq)
            if compact and "before" in d:
                found.setdefault("refill" if d["before"] == 0 else "partial", seq)
        if kind == "reload_cancelled" and d.get("reason") == "swap":
            if compact:
                found.setdefault("cancel", seq)
            if drill == 7:
                found.setdefault("swap", seq)
        if drill == 3 and kind == "heard" and d.get("reason") == "shot":
            found.setdefault("listeners", seq)
        if drill == 4:
            if kind == "f01_step" and d["step"] in (1, 2, 19):
                found.setdefault({1:"stop", 2:"back_up", 19:"guided"}[d["step"]], seq)
            if kind == "pose" and d["low"] and abs(d["x"]) < 1.4 and 1.35 < d["z"] < 4.65:
                found.setdefault("under", seq)
            if kind == "stance" and d["blocked"] and d["before"] == d["after"]:
                found.setdefault("blocked", seq)
            if kind == "f01_pause" and d["low"] and d["paused"]:
                found.setdefault("pause", seq)
            if kind == "c_release" and d["duration"] >= 500:
                found.setdefault("hold", seq)
        if drill == 5 and kind == "crawl_check" and d["task"] in metrics.get("F02_observed", ()):
            found.setdefault(d["task"], seq)
    for rows in attempts.values():
        trial(rows, found)
    return found


def trial(rows, found):
    """Never join a gate, item, strike or route across a reset."""
    drill = rows[0].get("drill")
    if drill not in (0, 6, 7, 8, 9):
        return
    done, warnings, drops = set(), {}, {}
    commitments = {}
    listeners = defaultdict(set)
    shots = 0
    for e in rows:
        kind, d = e["type"], e["data"]

        def mark(key):
            done.add(key)
            found.setdefault(key, e["seq"])

        if drill == 6:
            if kind == "posture" and d["allowed"]:
                if d["after"]["prone"]:
                    mark("prone")
                elif d["after"]["low"]:
                    mark("crouch")
            if kind == "course" and d["action"] in ("sprint","jump","dash","wide","narrow","step","high","slope","steep"):
                mark(d["action"])
            if kind == "regions" and d["visible"]:
                mark("overlay")
        if drill in (0, 6) and kind == "view" and d["before"] != d["after"]:
            mark("switch" if drill == 0 else "camera")
        if drill == 0 and kind == "passage":
            mark("tunnel")
        if kind == "object" and d["accepted"]:
            if drill == 7:
                if d["action"] == "take" and d["reason"] in ("took tag","took ammo"):
                    item = d["reason"].split()[1]
                    mark("take_" + item)
                    if drops.get(d["id"]) == item:
                        mark("recover")
                    if item == "ammo" and d["added"] > 0:
                        mark("transfer")
                elif d["action"] == "drop" and d["reason"] in ("dropped tag","dropped ammo"):
                    drops[d["id"]] = d["reason"].split()[1]
                    mark("drop_" + drops[d["id"]])
            if drill == 0 and d["action"] == "take" and d["reason"] == "took tag":
                mark("tag")
        if drill == 8:
            if kind == "gate":
                if d["closed"]:
                    mark("close")
                elif "close" in done:
                    mark("reopen")
            if kind == "heard" and d["reason"] == "call" and d.get("closed"):
                mark("call")
            if kind == "actor" and d["kind"] == "infected":
                if d["cue"] == "sight":
                    mark("sight")
                if d["state"] == "search":
                    mark("search")
                if d["state"] == "quiet" and "search" in done:
                    mark("quiet")
                if d["speed"] < 2.7 and d["hp"] < 100:
                    mark("leg")
            if kind == "reset" and d.get("retry") and "wound8" in done:
                mark("retry")
        if drill == 9 and kind == "heard" and d["reason"] == "shot" and d.get("attack"):
            listeners[d["attack"]].add(d["id"])
            if len(listeners[d["attack"]]) == 2:
                mark("both")
        if kind == "shot":
            shots += 1
            if d.get("lip") and d["result"] == "Surface hit":
                if drill == 7 and d["view"] == 3:
                    mark("lip")
                if drill == 0:
                    mark("cover")
            if drill == 7 and d.get("kind") == "trainer" and d["damage"] > 0:
                mark("clear")
            if drill == 8 and d.get("kill"):
                mark("fall")
            if drill == 9 and d.get("target_state") == "windup" and d.get("damage", 0) > 0:
                mark("counter")
        if kind == "windup":
            warnings[d["strike"]] = False
            commitments[d["strike"]] = d
        if kind == "dash" and d["allowed"]:
            for strike in d.get("warnings", []):
                if strike in warnings:
                    warnings[strike] = True
        if drill in (8,9) and kind in ("incoming", "evaded") and d.get("prone"):
            warning = commitments.get(d["strike"], {})
            if warning.get("low") and d.get("low"):
                if kind == "incoming":
                    mark("low_hit")
                elif warning.get("prone") and d.get("moved", 0) >= .5:
                    mark("low_escape")
            elif kind == "evaded" and warning.get("prone") is False and not d.get("low"):
                mark("duck")
        if kind == "incoming" and drill in (8, 9):
            mark(f"wound{drill}")
        if kind == "evaded" and warnings.get(d["strike"]) and d.get("moved", 0) >= .5:
            if drill in (8, 9):
                mark(f"dodge{drill}")
            if drill == 0:
                mark("escape")
                if {"tunnel", "tag", "switch", "cover"} <= done:
                    mark("armed")
                if {"tunnel", "tag", "switch"} <= done:
                    done.add("linked")
        if drill == 0 and kind == "reset" and not shots and "linked" in done:
            mark("silent")


def combine(sessions):
    sources = {}
    for row in sessions:
        if row["mode"] != "range" or row["origin"] == "automation":
            continue
        for key, seq in row["actions"].items():
            sources.setdefault(key, dict(session=row["session"], export=row["export"], seq=seq))
    return dict(verified=sources, remaining=[key for group in GROUPS.values() for key in group if key not in sources])


def markdown(report):
    verified = report["progress"]["verified"]
    total = len(verified) + len(report["progress"]["remaining"])
    rows = [s for s in report["sessions"] if s["mode"] == "range" and s["origin"] != "automation"]
    refs = {s["session"]: f"S{i}" for i, s in enumerate(rows, 1)}
    lines = ["# Your range checklist", "", f"**{len(verified)} of {total} actions recorded** across {len(rows)} player session{'s' if len(rows) != 1 else ''}.",
             "Play in any order. Press F8 to update. Keep the ZIPs here to retain evidence.",
             "Each check links to a session below and a row in events.jsonl. The optional guided sequence and linked escapes require one attempt.", ""]
    if report["failures"]:
        lines += [f"**Review needed** · {len(report['failures'])} invalid exports excluded. Earlier valid snapshots still count.", ""]
    for title, group in GROUPS.items():
        lines += [f"## {title} · {len(verified.keys() & group.keys())}/{len(group)}", ""]
        for key, label in group.items():
            ref = verified.get(key)
            evidence = f" · {refs[ref['session']]} #{ref['seq']}" if ref else ""
            lines.append(f"- [{'x' if ref else ' '}] {label}{evidence}")
        lines.append("")
    lines += ["## G06 and F15 · Tell Codex in your own words", "",
              "How did the sights, grip, slide and sound feel? Could you predict the warning and repeat an escape?",
              "Any camera clipping, stuck movement or confusing feedback?", "",
              "## Local evidence", "", "Only the latest valid export per session counts. Lab runs and extraction are separate.",
              "Legacy means an earlier export without an explicit source flag. Unchecked actions may lack telemetry.", ""]
    lines.extend(f"- {refs[s['session']]} · {s['session']} · export {s['export']} · {s['origin']}" for s in rows)
    return "\n".join(lines) + "\n"


def write(folder, report):
    path = Path(folder) / "playtest-progress.md"
    with tempfile.NamedTemporaryFile(mode="w", encoding="utf8", dir=folder, delete=False) as tmp:
        tmp.write(markdown(report))
    os.replace(tmp.name, path)
