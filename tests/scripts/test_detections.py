"""Tests for scripts/check-detections.py. Run by policy-test.sh and the detections workflow."""
import contextlib
import importlib.util
import io
import pathlib
import shutil
import tempfile
import unittest

import yaml

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("check_detections", ROOT / "scripts/check-detections.py")
cd = importlib.util.module_from_spec(spec)
spec.loader.exec_module(cd)


class Folder(unittest.TestCase):
    """Copies detections/ to a temporary folder, changes one thing, and runs the checker on it."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = pathlib.Path(self.tmp.name)
        for f in (ROOT / "detections").glob("*.yaml"):
            shutil.copy(f, self.dir)

    def tearDown(self):
        self.tmp.cleanup()

    def edit(self, name, change):
        path = self.dir / name
        data = yaml.safe_load(path.read_text())
        change(data)
        path.write_text(yaml.safe_dump(data, sort_keys=False))

    def run_check(self, *extra):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            rc = cd.main(["--dir", str(self.dir), *extra])
        return rc, out.getvalue()

    def assertRefused(self, reason):
        rc, out = self.run_check()
        self.assertEqual(rc, 1, out)
        self.assertIn(reason, out)

    def test_repo_rules_pass(self):
        rc, out = self.run_check()
        self.assertEqual(rc, 0, out)
        self.assertIn("2 evaluated offline", out)

    def test_break_glass_misses_its_samples_when_the_ids_go(self):
        self.edit("lz-break-glass-sign-in.yaml", lambda r: r.update(query=r["query"].replace("UserId in (${break_glass_object_ids})", 'UserId in ("nobody")')))
        self.assertRefused("lz-break-glass-sign-in.yaml: missed its fire samples")

    def test_rule_that_matches_everything_fires_on_quiet_samples(self):
        self.edit("lz-break-glass-sign-in.yaml", lambda r: r.update(query="SigninLogs\n| project TimeGenerated, UserPrincipalName\n"))
        self.assertRefused("fired on its quiet samples")

    def test_canary_missing_a_cloud(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(triggerThreshold=2, query=r["query"].replace('ResourceGroup =~ "rg-lz-detection-canary"', 'ResourceGroup =~ "rg-renamed"')))
        self.assertRefused("lz-detection-canary.yaml: missed its fire samples (2 rows, needs gt 2)")

    def test_missing_owner(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.pop("owner"))
        self.assertRefused("lz-detection-canary.yaml: missing owner")

    def test_bad_severity(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(severity="Critical"))
        self.assertRefused("severity must be one of")

    def test_bad_tactic_and_technique(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(tactics=["Evasion"], relevantTechniques=["1562", "T1562.008"]))
        rc, out = self.run_check()
        self.assertEqual(rc, 1)
        for reason in ("tactic Evasion isn't a Sentinel tactic", "technique 1562 must look like T1078", "technique T1562.008 must look like T1078"):
            self.assertIn(reason, out)

    def test_no_mitre_mapping(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(tactics=[]))
        self.assertRefused("tactics: name at least one MITRE ATT&CK tactic")

    def test_durations(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(queryFrequency="2h", queryPeriod="1h"))
        self.assertRefused("queryFrequency can't be longer than queryPeriod")
        self.edit("lz-detection-canary.yaml", lambda r: r.update(queryFrequency="1m", queryPeriod="15d"))
        rc, out = self.run_check()
        self.assertIn("queryFrequency must be between 5m and 14d", out)
        self.assertIn("queryPeriod must be between 5m and 14d", out)

    def test_unknown_field_and_template_variable(self):
        self.edit("lz-detection-canary.yaml", lambda r: r.update(query=r["query"] + "| where x == \"${tenant}\"\n"))
        self.assertRefused("query uses ${tenant}, which Terraform doesn't provide")
        self.edit("lz-detection-canary.yaml", lambda r: r.update(severty="High"))
        self.assertRefused("unknown field severty")

    def test_entity_mapping_column_must_be_in_the_query(self):
        self.edit("lz-break-glass-sign-in.yaml", lambda r: r["entityMappings"][0]["fieldMappings"][0].update(columnName="AccountName"))
        self.assertRefused("column AccountName isn't in the query")

    def test_rule_without_samples(self):
        (self.dir / "lz-detection-canary.samples.yaml").unlink()
        self.assertRefused("no lz-detection-canary.samples.yaml")

    def test_samples_without_a_rule(self):
        shutil.copy(self.dir / "lz-detection-canary.samples.yaml", self.dir / "lz-gone.samples.yaml")
        self.assertRefused("lz-gone.samples.yaml: samples for a rule that doesn't exist")

    def test_sample_column_not_in_table(self):
        self.edit("lz-detection-canary.samples.yaml", lambda s: s["fire"][0].update(Region="ap-southeast-2"))
        self.assertRefused("columns ['Region'] aren't in table AWSCloudTrail")

    def test_offline_refuses_kql_it_cannot_run(self):
        self.edit("lz-detection-canary.samples.yaml", lambda s: s.update(evaluate="offline"))
        self.edit("lz-sentinel-health-failure.samples.yaml", lambda s: s.update(evaluate="offline"))
        self.assertRefused("lz-sentinel-health-failure.yaml: can't be evaluated offline (operator summarize)")

    def test_render_writes_fixture_queries(self):
        out = self.dir / "kql"
        rc, text = self.run_check("--render", str(out))
        self.assertEqual(rc, 0, text)
        q = (out / "lz-break-glass-sign-in.fire.kql").read_text()
        self.assertIn("let SigninLogs_fixture = datatable(TimeGenerated:datetime, UserId:string", q)
        self.assertIn('SigninLogs_fixture\n| where UserId in ("00000000-0000-0000-0000-000000000021", "00000000-0000-0000-0000-000000000022")', q)
        self.assertNotIn("${", q)
        silent = (out / "lz-log-source-silent.fire.kql").read_text()
        self.assertEqual(silent.split("let AWSCloudTrail_fixture", 1)[0].count("datetime("), 150)


class Evaluator(unittest.TestCase):
    TABLES = {"T": {"TimeGenerated": "datetime", "A": "string", "B": "string"}}

    def count(self, query, rows):
        return cd.evaluate(query, self.TABLES, [{"table": "T", **r} for r in rows])

    def test_operators(self):
        rows = [{"A": "Alpha", "B": "x/lz-canary/y"}, {"A": "beta", "B": "lz-canaryish"}]
        self.assertEqual(self.count('T | where A == "alpha"', rows), 0)
        self.assertEqual(self.count('T | where A =~ "alpha"', rows), 1)
        self.assertEqual(self.count('T | where A != "beta"', rows), 1)
        self.assertEqual(self.count('T | where B has "LZ-CANARY"', rows), 1)
        self.assertEqual(self.count('T | where B !has "lz-canary"', rows), 1)
        self.assertEqual(self.count('T | where A in ("Alpha", "beta") and B has "y"', rows), 1)
        self.assertEqual(self.count('T | where A == "nope" or A == "beta"', rows), 1)
        self.assertEqual(self.count('T | where A !in ("Alpha")', rows), 1)

    def test_union_extend_project(self):
        rows = [{"A": "a"}, {"A": "b"}]
        q = 'union isfuzzy=true (T | where A == "a" | extend C = "one"), (T | where A == "b" | extend C = A)\n| project C'
        self.assertEqual(self.count(q, rows), 2)

    def test_unknown_column_is_an_error_not_a_skip(self):
        with self.assertRaises(ValueError):
            self.count('T | where Missing == "a"', [])
        with self.assertRaises(ValueError):
            self.count("T | project Missing", [])

    def test_unsupported(self):
        for q in ("T | summarize count()", "T | where TimeGenerated > ago(1h)", "Other | take 1"):
            with self.assertRaises(cd.Unsupported):
                self.count(q, [])


if __name__ == "__main__":
    unittest.main()
