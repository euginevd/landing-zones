"""Dry run of the production change gate in scripts/pipeline/change.py against a fake ServiceNow. Run by policy-test.sh."""
import importlib.util
import os
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("change", ROOT / "scripts/pipeline/change.py")
change = importlib.util.module_from_spec(spec)
spec.loader.exec_module(change)


class FakeServiceNow:
    def __init__(self, states):
        self.states, self.calls = list(states), []

    def __call__(self, method, path, body=None):
        self.calls.append((method, path, body))
        if method == "POST":
            return {"sys_id": {"value": "c0ffee"}, "number": {"value": "CHG0040001"}}
        if method == "GET":
            return {"state": {"value": self.states.pop(0) if len(self.states) > 1 else self.states[0]}}
        return {}


class Gate(unittest.TestCase):
    def setUp(self):
        os.environ["SN_STANDARD_TEMPLATE"] = "tmpl01"

    def test_only_production_roots_are_gated(self):
        self.assertTrue(change.is_production("platform/aws/40-security"))
        self.assertTrue(change.is_production("tenants/amla/aws/prod/sydney"))
        self.assertFalse(change.is_production("tenants/amla/aws/dev/sydney"))

    def test_create_links_the_pr_and_ticket(self):
        sn = FakeServiceNow([])
        self.assertEqual(change.create("tenants/amla/aws/prod/sydney", "Plan: 2 to add", "228", "RITM0012345", "https://run", sn), ("c0ffee", "CHG0040001"))
        method, path, body = sn.calls[0]
        self.assertEqual((method, path), ("POST", "/api/sn_chg_rest/change/standard/tmpl01"))
        self.assertIn("#228", body["description"])
        self.assertIn("RITM0012345", body["description"])
        self.assertIn("Plan: 2 to add", body["description"])

    def test_apply_waits_until_authorised(self):
        sn = FakeServiceNow(["-5", "-3", "-2"])
        slept = []
        self.assertEqual(change.wait("c0ffee", 600, 60, sn, slept.append), 0)
        self.assertEqual(len(slept), 2, "polled until Scheduled")

    def test_refused_or_slow_changes_stop_the_apply(self):
        self.assertEqual(change.wait("c0ffee", 600, 60, FakeServiceNow(["-3", "4"]), lambda s: None), 1)
        self.assertEqual(change.wait("c0ffee", 120, 60, FakeServiceNow(["-3"]), lambda s: None), 2)

    def test_close_moves_through_implement(self):
        sn = FakeServiceNow(["-2"])
        change.close("c0ffee", True, sn)
        self.assertEqual([b["state"] for m, _, b in sn.calls if m == "PATCH"], ["-1", "3"])
        sn = FakeServiceNow(["4"])
        change.close("c0ffee", False, sn)
        self.assertFalse([c for c in sn.calls if c[0] == "PATCH"], "a cancelled change is left alone")


if __name__ == "__main__":
    unittest.main()
