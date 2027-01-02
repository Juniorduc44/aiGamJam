"""Synthetic reports only. These tests do not measure a real game."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from browser_game_check import check_record

TOOLS = Path(__file__).resolve().parent
TEMPLATE = TOOLS.parent / "_templates/browser-run.json"


class BrowserGameCheckTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.path = Path(temp.name) / "run.json"
        self.proof = self.path.with_name("trace.txt")
        self.proof.write_text("synthetic trace", encoding="utf-8")
        self.run = json.loads(TEMPLATE.read_text(encoding="utf-8"))
        shared = dict(backend="native", count=9, width=800, height=600)
        self.run.update(**shared, build="synthetic", browser="browser fixture", renderer="device",
                        scenario="nine bodies", hardware="test", foreground=True,
                        fixed_resolution=True, frames_ms=[10] * 100)
        self.run["target"].update(**shared, min_seconds=1, min_frames=100,
                                  fps=100, p95_ms=10, p99_ms=11)
        for row in self.run["checks"].values():
            row.update(status="PASS", evidence=[self.proof.name], reason="")

    def report(self, **updates):
        return check_record({**self.run, **updates}, self.path)

    def test_positive_and_exclusions(self):
        self.run["checks"]["audio"] = dict(status="N/A", reason="Silent game")
        result = self.report()
        self.assertEqual((result["status"], result["metrics"]["fps"]), ("PASS", 100))
        self.assertEqual(result["excluded"], {"audio": "Silent game"})

    def test_target_and_backend_must_match(self):
        for change in (dict(backend="fallback"), dict(renderer="ANGLE SwiftShader"),
                       dict(foreground=False), dict(fixed_resolution=False), dict(width=1024),
                       dict(height=1), dict(count=8), dict(hardware=""), dict(build="")):
            with self.subTest(change=change):
                self.assertEqual(self.report(**change)["status"], "NOT_TESTED")
        self.run["target"]["backend"] = "fallback"
        self.assertEqual(self.report(backend="fallback", renderer="SwiftShader")["status"], "PASS")

    def test_insufficient_capture(self):
        for frames in ([], [9] * 100, [20] * 50):
            self.assertEqual(self.report(frames_ms=frames)["status"], "NOT_TESTED")

    def test_slow_tail_and_average(self):
        report = self.report(frames_ms=[10] * 94 + [25] * 6)
        self.assertEqual(report["status"], "FAIL")
        self.assertEqual(report["failed"], ["fps", "p95_ms", "p99_ms"])
        self.run["target"].update(fps=80)
        self.assertEqual(self.report(frames_ms=[10] * 98 + [20] * 2)["failed"], ["p99_ms"])

    def test_evidence_is_required_for_every_applicable_result(self):
        self.run["checks"]["input"]["evidence"].append("missing.txt")
        self.assertEqual(self.report()["status"], "NOT_TESTED")
        self.proof.write_bytes(b"")
        self.assertEqual(self.report()["status"], "NOT_TESTED")
        self.run["checks"]["console"]["status"] = "FAIL"
        self.assertEqual(self.report()["status"], "FAIL")

    def test_paths_and_record_self_reference(self):
        self.path.write_text("{}", encoding="utf-8")
        for name in (self.path.name, str(self.proof), "../outside.txt", ""):
            with self.subTest(name=name), self.assertRaises(ValueError):
                self.run["checks"]["ai"]["evidence"] = [name]
                self.report()

    def test_missing_or_skipped(self):
        del self.run["checks"]["freeze"]
        self.assertEqual(self.report()["status"], "NOT_TESTED")
        self.run["checks"]["freeze"] = dict(status="NOT_TESTED", reason="No pause capture")
        self.assertEqual(self.report()["status"], "NOT_TESTED")
        for key, reason in (("freeze", " "), ("render", "No rendering")):
            with self.subTest(key=key), self.assertRaises(ValueError):
                self.run["checks"][key] = dict(status="N/A", reason=reason)
                self.report()
            del self.run["checks"][key]

    def test_invalid_timing(self):
        for v in (0, -1, True, "10", float("nan"), float("inf")):
            with self.subTest(v=v), self.assertRaises(ValueError):
                self.report(frames_ms=[v])
        for change in (dict(fps=False), dict(p99_ms=3), dict(min_frames=4.2), dict(count=-2)):
            with self.subTest(change=change), self.assertRaises(ValueError):
                self.report(target={**self.run["target"], **change})

    def test_cli_status_codes(self):
        for expected, content in enumerate((json.dumps(self.run),
                                            json.dumps({**self.run, "frames_ms": [34] * 100}),
                                            '{"checks": {}, "checks": {}}',
                                            TEMPLATE.read_text(encoding="utf-8"))):
            self.path.write_text(content, encoding="utf-8")
            p = subprocess.run([sys.executable, "-B", str(TOOLS / "browser_game_check.py"), str(self.path)],
                               capture_output=True, text=True)
            self.assertEqual(p.returncode, expected, p.stdout + p.stderr)
            self.assertEqual(json.loads(p.stdout)["status"], ("PASS", "FAIL", "INVALID", "NOT_TESTED")[expected])


if __name__ == "__main__":
    unittest.main()
