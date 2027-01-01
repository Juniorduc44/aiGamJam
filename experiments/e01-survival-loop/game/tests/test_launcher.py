"""Exercise portable discovery and existing archive extraction without requiring installed Godot."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile
import unittest
import zipfile

LAUNCHER = Path(__file__).resolve().parents[1] / "play.sh"
NAME = "Godot_v4.8-stable_linux.x86_64"
FAKE = b'#!/bin/sh\nif [ "$1" = "--version" ]; then echo 4.8.stable.fixture; else echo "FIXTURE ARGS: $*"; fi\n'


class LauncherTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(prefix="launcher fixture ")
        self.home = Path(self.tmp.name)
        self.location = self.home / "Downloads/games/Godot_Engine"
        self.location.mkdir(parents=True)
        self.bin = self.home / "bin"
        self.bin.mkdir()
        # No Godot on PATH: only core commands needed by the launcher.
        for command in ("dirname", "basename", "mkdir", "mktemp", "chmod", "mv", "rm", "python3"):
            executable = shutil.which(command)
            if not executable:
                self.skipTest(f"Missing {command}")
            (self.bin / command).symlink_to(executable)
        self.env = {**os.environ, "HOME": str(self.home), "XDG_CACHE_HOME": str(self.home / "cache"), "PATH": str(self.bin)}
        for key in ("GODOT_BIN", "GODOT_ENGINE_DIR", "DEAD_SIGNAL_GPU"):
            self.env.pop(key, None)

    def tearDown(self):
        self.tmp.cleanup()

    def run_launcher(self, *args):
        return subprocess.run(["/bin/bash", str(LAUNCHER), *args], env=self.env, cwd=self.home,
                              capture_output=True, text=True)

    def install_fake(self, path):
        path.write_bytes(FAKE)
        path.chmod(0o700)

    def test_portable_engine_without_path(self):
        self.install_fake(self.location / NAME)
        proc = self.run_launcher("--diagnose")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertIn(str(self.location / NAME), proc.stdout)

    def test_zip_only_discovery_and_cached_reuse(self):
        with zipfile.ZipFile(self.location / (NAME + ".zip"), "w") as archive:
            archive.writestr(NAME, FAKE)
        proc = self.run_launcher("--test")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        cached = self.home / "cache/dead-signal/engine" / NAME
        self.assertTrue(cached.is_file())
        self.assertIn("--headless", proc.stdout)
        self.assertIn("res://tests/smoke.gd", proc.stdout)
        self.assertFalse(list(cached.parent.glob(".godot-*")))
        self.assertEqual(self.run_launcher("--diagnose").returncode, 0)

    def test_default_range_and_extraction(self):
        self.install_fake(self.location / NAME)
        for args in [(), ("--range",)]:
            result = self.run_launcher(*args)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn("res://range/bay.tscn", result.stdout)
        result = self.run_launcher("--extraction")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("FIXTURE ARGS: --path", result.stdout)
        self.assertNotIn("bay.tscn", result.stdout)

    def test_explicit_override(self):
        path = self.home / "my engine"
        self.install_fake(path)
        self.env["GODOT_BIN"] = str(path)
        proc = self.run_launcher("--diagnose")
        self.assertEqual(proc.returncode, 0, proc.stderr)
        self.assertIn(str(path), proc.stdout)

    def test_missing_engine(self):
        proc = self.run_launcher("--diagnose")
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("not found", proc.stderr)

    def test_incompatible_explicit_version(self):
        path = self.home / "bad engine"
        path.write_text("#!/bin/sh\necho 4.7.stable\n")
        path.chmod(0o700)
        self.env["GODOT_BIN"] = str(path)
        proc = self.run_launcher("--diagnose")
        self.assertNotEqual(proc.returncode, 0)
        self.assertIn("Godot 4.8", proc.stderr)


if __name__ == "__main__":
    unittest.main()
