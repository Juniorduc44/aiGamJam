import unittest
import tempfile
from pathlib import Path

import playtest_progress as checklist


def events(*rows, drill=0, attempt="a"):
    return [dict(type=kind, data=data, drill=drill, drill_id=attempt, seq=i)
            for i, (kind, data) in enumerate(rows, 1)]


class ProgressTests(unittest.TestCase):
    def test_one_source_per_check_across_unordered_sessions(self):
        def session(s, origin, **actions):
            return dict(mode="range", session=s, export=1, origin=origin, actions=actions)
        rows = [session("a", "player", stand=7), session("b", "automation", guided=5),
                session("c", "legacy", stand=2, deny_up=3)]
        progress = checklist.combine(rows)
        self.assertEqual(set(progress["verified"]), {"stand", "deny_up"})
        self.assertEqual(progress["verified"]["stand"]["seq"], 7)
        self.assertIn("guided", progress["remaining"])
        self.assertEqual(checklist.origin({"audio": "Dummy"}), "automation")
        self.assertEqual(checklist.origin({"audio": "Dummy", "automated": False}), "player")
        report = dict(sessions=rows, progress=progress, failures=[{}])
        with tempfile.TemporaryDirectory() as d:
            checklist.write(d, report)
            checklist.write(d, report)
            text = (Path(d)/"playtest-progress.md").read_text()
            self.assertEqual(text.count("[x]"), 2)
            self.assertIn("1 invalid", text)
            self.assertIn("S2 #3", text)

    def test_cover_and_dodge_must_share_attempt(self):
        prep = events(("passage", {}), ("object", dict(accepted=True, action="take", reason="took tag")),
                      ("view", dict(before=1, after=3)))
        shot = events(("shot", dict(result="Surface hit", lip=True)))
        dodge = events(("windup", dict(strike="z")), ("dash", dict(allowed=True, warnings=["z"])),
                       ("evaded", dict(strike="z", moved=1)))
        reset = events(("reset", {}))
        self.assertIn("armed", checklist.actions(prep+shot+dodge, {}))
        self.assertNotIn("silent", checklist.actions(prep+dodge, {}))
        self.assertIn("silent", checklist.actions(prep+dodge+reset, {}))
        self.assertNotIn("silent", checklist.actions(prep+dodge+shot+reset, {}))
        shot[0]["data"]["lip"] = False
        self.assertNotIn("armed", checklist.actions(prep+shot+dodge, {}))
        shot[0]["data"]["lip"] = True
        for e in dodge:
            e["drill_id"] = "b"
        self.assertNotIn("armed", checklist.actions(prep+shot+dodge, {}))
        dodge[-1]["data"]["strike"] = "other"
        self.assertNotIn("escape", checklist.actions(dodge, {}))

    def test_evidence_not_intent(self):
        rows = events(("input", dict(action="jump")), ("dash", dict(allowed=False)),
                      ("posture", dict(allowed=False)), drill=6)
        self.assertEqual(checklist.actions(rows, {}), {})
        rows += events(("course", dict(action="jump")), drill=6)
        self.assertEqual(set(checklist.actions(rows, {})), {"jump"})
        listeners = events(("heard", dict(attack="a", id="1", reason="shot")),
                           ("heard", dict(attack="b", id="2", reason="shot")), drill=9)
        self.assertNotIn("both", checklist.actions(listeners, {}))
        listeners[1]["data"]["attack"] = "a"
        self.assertIn("both", checklist.actions(listeners, {}))

    def test_identity_and_compact_only(self):
        rows = events(("object", dict(accepted=True, action="drop", reason="dropped tag", id="1")),
                      ("object", dict(accepted=True, action="take", reason="took tag", id="2", added=0)),
                      ("shot", dict(stance="prone", view=3, aimed=True)), drill=7)
        self.assertEqual(set(checklist.actions(rows, {})), {"take_tag", "drop_tag"})
        rows[1]["data"]["id"] = "1"
        rows += events(("presentation", dict(compact=True)), drill=7)
        self.assertTrue({"recover", "prone_3", "aimed"} <= checklist.actions(rows, {}).keys())

    def test_low_warning_is_not_an_escape(self):
        rows = events(("windup", dict(strike="a", prone=False, low=False)),
                      ("evaded", dict(strike="a", prone=True, low=False, moved=0)),
                      ("windup", dict(strike="b", prone=True, low=True)), drill=8)
        self.assertEqual(set(checklist.actions(rows, {})), {"duck"})
        rows += events(("evaded", dict(strike="b", prone=True, low=True, moved=1)), drill=8)
        self.assertEqual(set(checklist.actions(rows, {})), {"duck","low_escape"})
        rows[-1]["data"]["moved"] = 0
        self.assertNotIn("low_escape", checklist.actions(rows, {}))

    def test_earlier_pose_evidence_is_scoped_to_one_life(self):
        rows = events(("presentation", dict(compact=True)), ("pose", dict(prone=False, low=True)), drill=3)
        shot = events(("shot", dict(view=3)), drill=3, attempt="b")
        self.assertNotIn("crouched_3", checklist.actions(rows + shot, {}))
        shot[0]["drill_id"] = "a"
        self.assertIn("crouched_3", checklist.actions(rows + shot, {}))
