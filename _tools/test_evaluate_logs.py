import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
import zipfile

import evaluate_logs as logs


class LogChecks(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)

    def fixture(self, export=1, damage=25, seq=2, mode="range", incoming=None):
        path = self.root / f"{export}.zip"
        state = dict(shots=1, kills=0, ammo=11, cells=0)
        shot = dict(hit=True, shot=1)
        if mode == "range":
            state.update(presses=1, contacts=1, drill_id="new", player="p")
            shot.update(press=1, drill="old", source="p", attack="p-1", ammo_after=11,
                        victim="v", event="p-1-impact", hp_before=25, remaining=0,
                        damage=damage, kill=True, kind="infected")
        events = [dict(seq=1, ms=0, type="start", data=dict(mode=mode)),
                  dict(seq=seq, ms=5, type="shot", drill=3, drill_id="old", data=shot),
                  dict(seq=3, ms=6, type="state", data=state)]
        summary = (f"Dead Signal E02.03    {'a'*20}    report {export}\n"
                   "Session through F8, 3 events. Time is milliseconds since launch.\n"
                   + json.dumps(state) + "\nEvent counts including rejection reasons\n"
                   + json.dumps(dict(start=1, shot=1, state=1)))
        with zipfile.ZipFile(path, "w") as z:
            z.writestr("summary.txt", summary)
            z.writestr("events.jsonl", "\n".join(map(json.dumps, events)))
            if mode == "range":
                z.writestr("interactions.json", json.dumps([shot]))
                z.writestr("incoming.json", json.dumps(incoming or []))
        return path

    def test_reset_and_missing_coverage(self):
        result = logs.evaluate(self.fixture())
        self.assertEqual(result["metrics"]["session_kills"], 1)
        self.assertEqual(result["metrics"]["current_drill_kills"], 0)
        self.assertIn("Crossing", str(result["findings"]))

    def test_latest_numeric_export(self):
        report = logs.scan([self.fixture(10), self.fixture(2)])
        self.assertEqual([r["export"] for r in report["sessions"]], [10])

    def test_extraction(self):
        metrics = logs.evaluate(self.fixture(mode="extraction"))["metrics"]
        self.assertEqual(metrics["session_hits"], 1)
        self.assertNotIn("presses", metrics)

    def test_mixed_batch(self):
        broken = self.root / "broken.zip"
        broken.write_bytes(b"broken")
        report = logs.scan([broken, self.fixture(), self.fixture(2, damage=30),
                            self.fixture(3, seq=1), self.fixture(4, incoming=[{}])])
        self.assertEqual(len(report["failures"]), 4)
        self.assertEqual(report["sessions"][0]["export"], 1)

    def test_incomplete_clearance(self):
        metrics, notes = {}, []
        logs.check_clearance([dict(type="f01_start", drill=4, data={})], metrics, notes)
        self.assertEqual(metrics["F01_steps"], "0/19")
        self.assertIn("standing stop", notes[0])

    def test_clearance_rejects_changed_ammo_and_skipped_steps(self):
        start = dict(type="f01_start", drill=4, data={})
        before = dict(low=True, ammo=12)
        bad = dict(before=before, after=dict(before, ammo=11), blocked=True)
        for kind, data in [("stance", bad), ("f01_step", dict(step=2))]:
            with self.assertRaises(logs.Invalid):
                logs.check_clearance([start, dict(type=kind, drill=4, data=data)], {}, [])

    def test_crawl_partial_and_invalid_block(self):
        standing = dict(prone=False, low=False, z=8)
        start = dict(type="crawl_start", drill=5, data=standing)
        metrics, notes = {}, []
        logs.check_crawl([start], metrics, notes)
        self.assertEqual(metrics["F02_checks"], "0/14")
        self.assertIn("deny_up", notes[0])
        bad = dict(before=standing, after=dict(standing, z=7), allowed=False)
        with self.assertRaises(logs.Invalid):
            logs.check_crawl([start, dict(type="crawl_request", drill=5, data=bad)], {}, [])

    def test_incoming_strike_requires_unique_matching_warning(self):
        def event(kind, **data):
            return dict(type=kind, drill_id="one", data=dict(source="a", strike="a-1", **data))
        cue = event("windup", target="p")
        wound = event("incoming", victim="p", drill="one", region="head", before=9, damage=9, after=0)
        metrics = {}
        logs.check_trials([cue, wound], {"one":"p"}, metrics)
        self.assertEqual(metrics["landed"], 1)
        for rows in ([wound], [cue, wound, wound], [cue, event("evaded"), wound]):
            with self.assertRaises(logs.Invalid):
                logs.check_trials(rows, {"one":"p"}, {})
        wound["data"]["after"] = 1
        with self.assertRaises(logs.Invalid):
            logs.check_trials([cue, wound], {"one":"p"}, {})

    def test_navigation_correlates_observer_and_attempt(self):
        def event(kind, **data):
            return dict(type=kind, drill_id="trial", data=dict(id="observer", plan=1, **data))
        plan = event("route", mode="unreachable", via=None)
        stall = event("navigation", attempt=1, outcome="stalled")
        resumed = event("navigation", attempt=2, outcome="resumed")
        detour = dict(type="route", drill_id="trial", data=dict(id="observer", plan=2,
                       mode="grid", via=[1,0,1]))
        for bad in ([plan, resumed], [stall], [plan, plan], [plan, stall, detour, resumed]):
            with self.assertRaises(logs.Invalid):
                logs.check_trials(bad, {}, {})
        resumed["data"]["plan"] = 2
        metrics = {}
        logs.check_trials([plan, stall, detour, resumed], {}, metrics)
        self.assertEqual(metrics["navigation"], dict(grid=1, unreachable=1, stalled=1, resumed=1))

    def test_detection_evidence(self):
        def check(kind, **details):
            metrics = {}
            logs.check_trials([dict(type=kind, drill_id="one", data=details)], {"one":"p"}, metrics)
            return metrics["perception"]
        warning = dict(target="p", strike="s", source="a", distance=.85, awareness=1, visible="hand")
        self.assertEqual(check("windup", **warning)["verified_windups"], 1)
        for change in (dict(distance=.851), dict(visible=""), dict(awareness=.99)):
            with self.assertRaises(logs.Invalid):
                check("windup", **(warning | change))
        self.assertEqual(check("heard", base=34, covered=True, radius=23.12)["covered_sounds"], 1)
        with self.assertRaises(logs.Invalid):
            check("heard", base=34, covered=True, radius=34)
        shadow = dict(kind="infected", awareness=0, part="", cue="shadow", locked=False)
        row = dict(type="actor", data=dict(shadow, perception="alert"))
        with self.assertRaises(logs.Invalid):
            logs.check_trials([row], {}, {})

    def test_pack_cannot_refill_on_reset(self):
        take = dict(type="object", drill_id="one",
                    data=dict(id="tag", accepted=True, action="take", added=6, before=1, after=7))
        for rows in ([take, take], [take, dict(take, drill_id="two")]):
            with self.assertRaises(logs.Invalid):
                logs.check_trials(rows, {}, {})

    def test_last_round_and_audio(self):
        shot = dict(ammo_before=1, ammo_after=0, locked=True, aimed=True)
        trial = [dict(type="presentation", data=dict(compact=True, aim=1)),
                 dict(type="shot", data=shot), dict(type="audio", data=dict(cue="shot"))]
        metrics = {}
        logs.check_trials(trial, {}, metrics)
        self.assertEqual(metrics["aimed_shots"], 1)
        self.assertEqual(metrics["last_rounds"], 1)
        with self.assertRaises(logs.Invalid):
            logs.check_trials(trial[:-1], {}, {})
        shot["locked"] = False
        with self.assertRaises(logs.Invalid):
            logs.check_trials(trial, {}, {})

    def test_cli(self):
        def run(code):
            result = subprocess.run([sys.executable, logs.__file__, str(self.root), "--json"],
                                    capture_output=True, text=True)
            self.assertEqual(result.returncode, code)
            return json.loads(result.stdout)
        self.assertEqual(run(2)["archives"], 0)
        self.fixture()
        self.assertEqual(run(0)["archives"], 1)
        self.fixture(2, seq=4)
        self.assertEqual(len(run(1)["failures"]), 1)

    def test_strike_cannot_change_height(self):
        rows = [dict(type="windup", drill_id="one", data=dict(source="a", strike="a-1", target="p", low=False)),
                dict(type="evaded", drill_id="one", data=dict(source="a", strike="a-1", low=True))]
        with self.assertRaises(logs.Invalid):
            logs.check_trials(rows, {"one":"p"}, {})
