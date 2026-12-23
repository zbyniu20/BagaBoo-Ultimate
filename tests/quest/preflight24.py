"""Offline regression for the Chromebook entry point, without SDKs or credentials."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]


class Preflight(unittest.TestCase):
    def setUp(self):
        home = tempfile.TemporaryDirectory()
        self.addCleanup(home.cleanup)
        self.home = Path(home.name)
        self.env = dict(PATH=os.environ["PATH"], HOME=home.name, LC_ALL="C.UTF-8")

    def blocked(self, *args):
        result = subprocess.run(["bash", ROOT/"tools/quest_beta.sh", *args], env=self.env,
                                cwd=self.home, stdin=subprocess.DEVNULL, capture_output=True,
                                text=True, timeout=30)
        self.assertNotEqual(result.returncode, 0)
        self.assertNotIn("Traceback", result.stderr)
        return result.stdout + result.stderr

    def test_isolated_diagnostic(self):
        msg = self.blocked("check", "diagnostic")
        self.assertIn("BLOCKED", msg)
        self.assertNotIn("libEOSSDK", msg)
        self.assertNotIn("Review", msg)
        self.assertIn("libEOSSDK", self.blocked("check", "voice"))
        self.assertFalse((self.home/".config").exists())

    def test_terminal_required(self):
        self.assertIn("terminal", self.blocked("review", "diagnostic"))
        self.assertFalse(list(self.home.rglob("*.json")))

    def test_incomplete_build(self):
        self.assertIn("BLOCKED", self.blocked("build", "voice"))
        self.assertFalse(list(self.home.rglob("*.apk")))
        self.assertFalse(list(self.home.rglob("build*")))

    def test_no_overwrite(self):
        self.env["QUEST_OUT"] = str(self.home)
        marker = self.home/"Quest-voice.apk"
        marker.write_bytes(b"keep")
        self.assertIn("existing output kept", self.blocked("build", "voice"))
        self.assertEqual(marker.read_bytes(), b"keep")


if __name__ == "__main__":
    unittest.main()
