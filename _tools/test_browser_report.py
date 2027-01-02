"""Synthetic timing data only. No live renderer is required."""
import unittest

from browser_report import assess


def fixture(**changes):
    return dict({"build": "synthetic", "scenario": "unit", "preset": "fixed",
                 "browser": "fixture", "renderer": "fixture", "width": 2560, "height": 1440,
                 "target_verified": True, "foreground": True, "fixed_resolution": True,
                 "warmup_seconds": 15, "frames_ms": [1000 / 60] * 3600}, **changes)


class BrowserTimingTests(unittest.TestCase):
    def test_reference_interval(self):
        row = assess(fixture())
        self.assertEqual((row["timing_only"], row["average_fps"], row["seconds"]), ("MET", 60, 60))

    def test_average_cannot_hide_a_stall(self):
        row = assess(fixture(frames_ms=[16] * 3750 + [100]))
        self.assertGreater(row["average_fps"], 60)
        self.assertEqual((row["timing_only"], row["missed"]), ("MISSED", ["max_frame_ms"]))

    def test_percentiles_and_rate(self):
        row = assess(fixture(frames_ms=[16] * 3600 + [30] * 300))
        self.assertEqual((row["p50_ms"], row["p95_ms"], row["p99_ms"]), (16, 30, 30))
        self.assertEqual(row["missed"], ["p95_ms", "p99_ms", "average_fps"])

    def test_slow_average_even_when_tails_pass(self):
        self.assertEqual(assess(fixture(frames_ms=[17.5] * 3600))["missed"], ["average_fps"])

    def test_wrong_conditions_are_never_rated(self):
        for change in ({"target_verified": False}, {"width": 1920}, {"height": 720},
                       {"foreground": False}, {"fixed_resolution": False},
                       {"frames_ms": [16] * 10}, {"warmup_seconds": 5}):
            with self.subTest(change=change):
                row = assess(fixture(**change))
                self.assertEqual(row["timing_only"], "INCOMPARABLE")
                self.assertTrue(row["ineligible"])

    def test_bad_data(self):
        for change in ({"frames_ms": []}, {"frames_ms": [True]}, {"frames_ms": [0]},
                       {"frames_ms": [-1]}, {"frames_ms": [float("nan")]},
                       {"frames_ms": [float("inf")]}, {"frames_ms": ["17"]},
                       {"target_verified": "false"}, {"warmup_seconds": None},
                       {"renderer": ""}, {"height": 1.1}):
            with self.subTest(change=change), self.assertRaises(ValueError):
                assess(fixture(**change))
