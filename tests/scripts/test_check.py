"""Regression tests for scripts/check.sh: a failed folder analysis must fail, not pass with 0 folders. Run by policy-test.sh."""
import os
import pathlib
import subprocess
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]


def check(*args):
    return subprocess.run([str(ROOT / "scripts/check.sh"), *args], cwd=ROOT, capture_output=True, text=True, timeout=60)


class Check(unittest.TestCase):
    def assert_aborted(self, out, message):
        self.assertEqual(out.returncode, 2, out.stdout + out.stderr)
        self.assertIn(message, out.stderr)
        self.assertNotIn("passed", out.stdout)

    def test_invalid_base_ref_fails(self):
        self.assert_aborted(check("--changed", "no-such-ref-0000"), "dependency analysis failed")

    def test_unwritable_provider_cache_fails(self):
        out = subprocess.run([str(ROOT / "scripts/check.sh"), "modules/shared/tags"], cwd=ROOT, capture_output=True, text=True, timeout=60,
                             env={**os.environ, "TF_PLUGIN_CACHE_DIR": "/proc/no-such-dir/cache"})
        self.assert_aborted(out, "provider cache /proc/no-such-dir/cache")

    def test_missing_path_fails(self):
        self.assert_aborted(check("no/such/folder"), "no such folder: no/such/folder")


if __name__ == "__main__":
    unittest.main(verbosity=1)
