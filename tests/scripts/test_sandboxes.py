"""Tests for sandbox expiry in scripts/vend.py and scripts/check-sandboxes.py. Run by policy-test.sh."""
import importlib.util
import os
import pathlib
import tempfile
import unittest

import yaml

ROOT = pathlib.Path(__file__).resolve().parents[2]


def load(name, path):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


vend = load("vend", "scripts/vend.py")
sandboxes = load("check_sandboxes", "scripts/check-sandboxes.py")


def sandbox_request(expires):
    text = (ROOT / "tests/requests/doca.yaml").read_text()
    text = text.replace("environments: [dev, prod]", f"environments: [sbx, dev, prod]\n  sandboxExpires: '{expires}'")
    return text.replace("    dev: 1000", "    sbx: 500\n    dev: 1000")


class Expiry(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.f = pathlib.Path(self.tmp.name) / "doca.yaml"

    def tearDown(self):
        self.tmp.cleanup()
        os.environ.pop("LZ_TODAY", None)

    def validate(self, expires, today):
        self.f.write_text(sandbox_request(expires))
        os.environ["LZ_TODAY"] = today
        return vend.validate(str(self.f))

    def test_expiry_is_required_for_sbx(self):
        self.f.write_text(sandbox_request("2027-01-10").replace("  sandboxExpires: '2027-01-10'\n", ""))
        self.assertFalse(vend.validate(str(self.f)))

    def test_past_and_far_dates_are_refused(self):
        self.assertTrue(self.validate("2027-01-10", "2026-12-20"))
        self.assertFalse(self.validate("2027-01-10", "2027-01-11"))
        self.assertFalse(self.validate("2027-06-01", "2026-12-20"))

    def test_report_warns_then_expires(self):
        self.f.write_text(sandbox_request("2027-01-10"))
        os.environ["LZ_TODAY"] = "2026-12-01"
        self.assertEqual(sandboxes.report([str(self.f)]), [])
        os.environ["LZ_TODAY"] = "2026-12-27"
        self.assertEqual([r["status"] for r in sandboxes.report([str(self.f)])], ["due"])
        os.environ["LZ_TODAY"] = "2027-01-11"
        self.assertEqual([r["status"] for r in sandboxes.report([str(self.f)])], ["expired"])

    def test_raise_decommissions_only_the_sandbox(self):
        self.f.write_text(sandbox_request("2027-01-10"))
        os.environ["LZ_TODAY"] = "2027-01-11"
        sandboxes.raise_decommission(str(self.f))
        req = yaml.safe_load(self.f.read_text())
        self.assertEqual({k: req["decommission"][k] for k in ("environments", "closeAfter")}, {"environments": ["sbx"], "closeAfter": "2027-02-10"})
        self.assertTrue(req["decommission"]["reason"].startswith("Sandbox expired") and req["decommission"]["finalBackup"].startswith("none:"))
        self.assertEqual(req["kind"], "Modify")
        self.assertTrue(self.f.read_text().startswith("# Test request for Google Cloud"))
        self.assertTrue(vend.validate(str(self.f)), "a raised decommission must still pass the schema")
        self.assertEqual(sandboxes.report([str(self.f)]), [], "a decommissioning sandbox is no longer reported")

    def test_sandbox_only_request_becomes_decommission(self):
        text = sandbox_request("2027-01-10").replace("[sbx, dev, prod]", "[sbx]")
        self.f.write_text(text)
        os.environ["LZ_TODAY"] = "2027-01-11"
        sandboxes.raise_decommission(str(self.f))
        self.assertEqual(yaml.safe_load(self.f.read_text())["kind"], "Decommission")


if __name__ == "__main__":
    unittest.main()
