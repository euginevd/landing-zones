"""Tests for scripts/check-attestation.py. Run by policy-test.sh."""
import importlib.util
import os
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("check_attestation", ROOT / "scripts/check-attestation.py")
att = importlib.util.module_from_spec(spec)
spec.loader.exec_module(att)


class Attestation(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.f = pathlib.Path(self.tmp.name) / "doca.yaml"

    def tearDown(self):
        self.tmp.cleanup()
        os.environ.pop("LZ_TODAY", None)

    def state(self, attested, today, cmdb=None):
        text = (ROOT / "requests/teams/doca.yaml").read_text()
        line = "  attestedOn: '2026-12-19'\n"
        self.assertIn(line, text)
        self.f.write_text(text.replace(line, f"  attestedOn: '{attested}'\n" if attested else ""))
        os.environ["LZ_TODAY"] = today
        rows = att.report([str(self.f)], cmdb)
        return rows[0]["status"] if rows else "current"

    def test_yearly_cycle(self):
        self.assertEqual(self.state("2026-01-15", "2026-12-01"), "current")
        self.assertEqual(self.state("2026-01-15", "2026-12-20"), "due")
        self.assertEqual(self.state("2026-01-15", "2027-01-20"), "overdue")
        self.assertEqual(self.state("2026-01-15", "2027-02-20"), "escalate")

    def test_never_attested_is_overdue(self):
        self.assertEqual(self.state(None, "2026-12-20"), "overdue")

    def test_retired_or_unknown_app_is_orphaned(self):
        self.assertEqual(self.state("2026-12-01", "2026-12-20", {"doca": "retired"}), "orphaned")
        self.assertEqual(self.state("2026-12-01", "2026-12-20", {}), "orphaned")
        self.assertEqual(self.state("2026-12-01", "2026-12-20", {"doca": "operational"}), "current")


if __name__ == "__main__":
    unittest.main()
