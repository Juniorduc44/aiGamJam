import subprocess
import tempfile
import unittest
from pathlib import Path

from checkpoint import check, record


class CheckpointTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)
        self.git("init", "-q")
        (self.root / "turnover").mkdir()
        self.write("turnover/current.md", "First handoff")
        self.write("game.txt", "Initial")
        self.git("add", ".")
        record(self.root, "material", "initial checkpoint")
        self.git("add", "turnover/checkpoint.json")
        self.git("-c", "user.name=T", "-c", "user.email=t@example.invalid", "commit", "-qm", "initial")

    def tearDown(self):
        self.tmp.cleanup()

    def git(self, *args):
        subprocess.run(["git", "-C", str(self.root), *args], check=True, capture_output=True)

    def write(self, name, text):
        (self.root / name).write_text(text)

    def test_fresh_clone_checkpoint(self):
        self.assertEqual(check(self.root)["kind"], "material")
        with tempfile.TemporaryDirectory() as copy:
            subprocess.run(["git", "clone", "-q", str(self.root), copy], check=True)
            self.assertEqual(check(Path(copy))["snapshot_sha256"], check(self.root)["snapshot_sha256"])

    def test_material_without_turnover_fails(self):
        self.write("game.txt", "New mechanic")
        self.git("add", "game.txt")
        with self.assertRaisesRegex(ValueError, "updated turnover"):
            record(self.root, "material", "New mechanic")

    def test_early_partial_checkpoint(self):
        self.write("game.txt", "work in progress")
        self.write("turnover/current.md", "Partial, test not run, next step")
        self.git("add", ".")
        record(self.root, "partial", "interruption risk")
        self.git("add", "turnover/checkpoint.json")
        self.assertEqual(check(self.root)["kind"], "partial")

    def test_nonmaterial_no_rewrite(self):
        self.write("game.txt", "Initial typo fixed")
        self.git("add", "game.txt")
        record(self.root, "nonmaterial", "Typo only; next action unchanged")
        self.git("add", "turnover/checkpoint.json")
        self.assertEqual(check(self.root)["kind"], "nonmaterial")

    def test_stale_snapshot_fails(self):
        self.write("game.txt", "Changed after receipt")
        self.git("add", "game.txt")
        with self.assertRaisesRegex(ValueError, "Stale receipt"):
            check(self.root)

    def test_unstaged_and_untracked_fail(self):
        self.write("game.txt", "Unstaged")
        with self.assertRaisesRegex(ValueError, "Unstaged"):
            check(self.root)
        self.git("restore", "game.txt")
        self.write("new.txt", "Untracked")
        with self.assertRaisesRegex(ValueError, "Unstaged"):
            record(self.root, "nonmaterial", "Cannot omit new file")

    def test_handoff_requires_update(self):
        self.write("game.txt", "Small change")
        self.git("add", ".")
        with self.assertRaisesRegex(ValueError, "updated turnover"):
            record(self.root, "handoff", "Session exit")


if __name__ == "__main__":
    unittest.main()
