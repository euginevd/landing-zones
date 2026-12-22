"""Tests for scripts/retire.py and the CMDB callback in scripts/pipeline/cmdb.py. Run by policy-test.sh."""
import datetime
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


retire = load("retire", "scripts/retire.py")
cmdb = load("cmdb", "scripts/pipeline/cmdb.py")
DECOMMISSION = "decommission:\n  environments: [{envs}]\n  closeAfter: '2027-02-01'\n  reason: App replaced by the new lending platform\n  finalBackup: RITM0012999 final backup\n"


class Retire(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self.tmp.name)
        (self.root / "requests/teams").mkdir(parents=True)
        self.f = self.root / "requests/teams/doca.yaml"
        for env in ("dev", "prod"):
            (self.root / f"tenants/doca/gcp/{env}/sydney").mkdir(parents=True)
            (self.root / f"tenants/doca/gcp/{env}/sydney/main.tf").write_text("")

    def tearDown(self):
        self.tmp.cleanup()
        os.environ.pop("LZ_TODAY", None)

    def write(self, envs):
        text = (ROOT / "tests/requests/doca.yaml").read_text()
        kind = "Decommission" if envs == "dev, prod" else "Modify"
        self.f.write_text(text.replace("kind: Create", f"kind: {kind}") + DECOMMISSION.format(envs=envs))

    def test_nothing_is_due_before_close_after(self):
        self.write("dev")
        os.environ["LZ_TODAY"] = "2027-01-31"
        self.assertEqual(retire.due([str(self.f)]), [])

    def test_partial_close_drops_the_environment(self):
        self.write("dev")
        os.environ["LZ_TODAY"] = "2027-02-01"
        [row] = retire.due([str(self.f)])
        self.assertEqual((row["folders"], row["whole"], row["ticket"]), (["tenants/doca/gcp/dev/sydney"], False, "RITM0012402"))
        retire.archive(row, self.root)
        self.assertFalse((self.root / "tenants/doca/gcp/dev").exists())
        self.assertTrue((self.root / "tenants/doca/gcp/prod/sydney").exists())
        req = yaml.safe_load(self.f.read_text())
        self.assertEqual((req["kind"], req["spec"]["environments"], list(req["spec"]["budgetMonthlyAud"])), ("Modify", ["prod"], ["prod"]))
        self.assertNotIn("decommission", req)
        self.assertEqual(req["metadata"]["history"], ["RITM0012402"])
        self.assertTrue(self.f.read_text().startswith("# Test request for Google Cloud"))
        self.assertTrue(retire.vend.validate(str(self.f)), "a trimmed request must still pass the schema")

    def test_whole_app_moves_to_the_archive(self):
        self.write("dev, prod")
        os.environ["LZ_TODAY"] = "2027-02-03"
        [row] = retire.due([str(self.f)])
        self.assertTrue(row["whole"])
        dst = retire.archive(row, self.root)
        self.assertEqual(dst, self.root / "requests/archive/doca.yaml")
        self.assertFalse(self.f.exists() or (self.root / "tenants/doca/gcp/prod").exists())
        self.assertTrue(dst.read_text().startswith("# Retired 2027-02-03"))
        self.assertEqual(yaml.safe_load(dst.read_text())["decommission"]["environments"], ["dev", "prod"])


class Callback(unittest.TestCase):
    def test_retire_posts_the_app_code(self):
        calls = []
        os.environ["SN_RETIRE_PATH"] = "/api/x_reef_lz/landing_zone/retire"
        cmdb.retire("doca", ["dev", "prod"], "RITM0012402", True, call=lambda *a: calls.append(a) or {}, today=datetime.date(2027, 2, 1))
        [(method, path, body)] = calls
        self.assertEqual((method, path), ("POST", "/api/x_reef_lz/landing_zone/retire"))
        self.assertEqual(body["app_code"], "doca")
        self.assertTrue(body["retired"])
        self.assertEqual(body["closed_on"], "2027-02-01")


if __name__ == "__main__":
    unittest.main()
