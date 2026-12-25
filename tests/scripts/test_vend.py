"""Regression tests for scripts/vend.py: unsafe values, malformed requests and batch preflight. Run by policy-test.sh."""
import copy
import importlib.util
import pathlib
import subprocess
import sys
import tempfile
import unittest

import yaml

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("vend", ROOT / "scripts/vend.py")
vend = importlib.util.module_from_spec(spec)
spec.loader.exec_module(vend)


def request_file(app):
    """An app's request: a real tenant's, or a test request for a cloud no real tenant runs on."""
    return next(d / f"{app}.yaml" for d in (ROOT / "requests/teams", ROOT / "tests/requests") if (d / f"{app}.yaml").is_file())


class Hcl(unittest.TestCase):
    def test_strings_cannot_interpolate_or_break_out(self):
        self.assertEqual(vend.hcl('a"b\\c\nd'), '"a\\"b\\\\c\\nd"')
        self.assertEqual(vend.hcl("x${var.secret}@reef.example.com"), '"x$${var.secret}@reef.example.com"')
        self.assertEqual(vend.hcl("%{ if true }x%{ endif }"), '"%%{ if true }x%%{ endif }"')

    def test_unicode_kept_and_controls_refused(self):
        self.assertEqual(vend.hcl("café 😀"), '"café 😀"')
        for bad in ("a\bb", "x\x01y", "\x7f", "\ud800", float("nan"), float("inf"), float("-inf")):
            with self.subTest(value=repr(bad)):
                self.assertRaises(vend.VendError, vend.hcl, bad)

    def test_encoded_strings_parse_as_hcl(self):
        src = "locals {\n  x = [" + ", ".join(vend.hcl(v) for v in ("café 😀", 'q"\\\n\t', "${x}%{y}")) + "]\n}\n"
        out = subprocess.run(["terraform", "fmt", "-"], input=src, capture_output=True, text=True)
        self.assertEqual(out.returncode, 0, out.stderr)

    def test_lists_and_scalars(self):
        self.assertEqual(vend.hcl(["a", "b"]), '["a", "b"]')
        self.assertEqual(vend.hcl(True), "true")
        self.assertEqual(vend.hcl(2000), "2000")


class Requests(unittest.TestCase):
    def check(self, text, expect_ok=False, name="amla"):
        with tempfile.TemporaryDirectory() as d:
            f = pathlib.Path(d) / f"{name}.yaml"
            f.write_text(text)
            self.assertEqual(vend.validate(str(f)), expect_ok)

    def test_malformed_yaml_empty_and_scalars_are_refused(self):
        for text in ("spec: [unclosed", "", "just a string\n", "- a\n- b\n", "spec: 3\n"):
            with self.subTest(text=text):
                self.check(text)

    def test_app_code_must_be_four_letters(self):
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        for code in ("aml", "amla1", "aml1", "AMLA", "aml-agents"):
            with self.subTest(code=code):
                bad = copy.deepcopy(req)
                bad["spec"]["app"] = code
                self.check(yaml.safe_dump(bad, sort_keys=False), name=code)

    def test_company_and_capability_are_required(self):
        """Without a company nobody could report on an account or keep other companies out of it (decision 0068)."""
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        for field, value in (("company", None), ("businessCapability", None), ("company", "Bank")):
            with self.subTest(field=field, value=value):
                bad = copy.deepcopy(req)
                bad["spec"].pop(field)
                if value:
                    bad["spec"][field] = value
                self.check(yaml.safe_dump(bad, sort_keys=False))

    def test_customer_data_is_always_restricted(self):
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        for data_class in ("public", "internal", "confidential"):
            with self.subTest(data_class=data_class):
                bad = copy.deepcopy(req)
                bad["spec"]["dataClass"] = data_class
                self.check(yaml.safe_dump(bad, sort_keys=False))

    def test_critical_on_a_material_provider_names_its_exit_plan(self):
        """CPS 230: a critical workload can't rest on a material provider without a way out."""
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        req["spec"].update(criticality="critical", materialProvider=True)
        req["spec"]["regions"]["recovery"] = "melbourne"
        self.check(yaml.safe_dump(req, sort_keys=False), expect_ok=True)
        req["spec"].pop("exitPlan")
        self.check(yaml.safe_dump(req, sort_keys=False))

    def test_unsafe_email_is_encoded_in_generated_hcl(self):
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        bad = copy.deepcopy(req)
        bad["spec"]["contacts"]["budget"] = ['x${file("/etc/passwd")}"@reef.example.com']
        files = dict(vend.tenant_files(bad, "requests/teams/amla.yaml", "aws"))
        main = next(iter(files.values()))["main.tf"]
        self.assertIn('"x$${file(\\"/etc/passwd\\")}\\"@reef.example.com"', main)
        out = subprocess.run(["terraform", "fmt", "-check", "-"], input=main, capture_output=True, text=True)
        self.assertEqual(out.returncode, 0, out.stderr)


class WebAppParts(unittest.TestCase):
    """Optional parts of a web app and its approved way out (decisions 0085, aws/0031 to aws/0033)."""

    def setUp(self):
        self.req = yaml.safe_load((ROOT / "requests/teams/arch.yaml").read_text())

    def valid(self, **spec):
        req = copy.deepcopy(self.req)
        for field, value in spec.items():
            req["spec"].pop(field) if value is None else req["spec"].update({field: value})
        with tempfile.TemporaryDirectory() as d:
            f = pathlib.Path(d) / "arch.yaml"
            f.write_text(yaml.safe_dump(req, sort_keys=False))
            return vend.validate(str(f))

    def test_the_group_can_own_an_app(self):
        self.assertEqual(self.req["spec"]["company"], "group")
        self.assertTrue(self.valid())

    def test_unsafe_combinations_are_refused(self):
        vpc = {"vpc": True, "internet": "approved", "destinations": ["github"]}
        for why, spec in {
            "AI outside Australia": {"regions": {"primary": "singapore"}},
            "AI that placement can't see": {"aiServices": []},
            "a database with no VPC": {"network": None},
            "a route with no destination": {"network": {"vpc": True, "internet": "approved"}},
            "an unknown destination": {"network": {**vpc, "destinations": ["example.com"]}},
            "destinations with no route": {"network": {**vpc, "internet": "none"}},
            "web app parts on another blueprint": {"workloadType": "ai-agent"},
            "an approved route on another blueprint": {"workloadType": "ai-agent", "webApp": None, "network": vpc},
        }.items():
            with self.subTest(why=why):
                self.assertFalse(self.valid(**spec))

    def test_other_clouds_refuse_the_optional_parts(self):
        self.req["spec"].pop("repo")
        self.assertRaises(vend.VendError, lambda: list(vend.tenant_files(self.req, "requests/teams/arch.yaml", "azure")))


class TeamRepo(unittest.TestCase):
    """spec.repo names a repo the team already has: trusted, never created, one app each (decision 0067)."""

    def request(self, app, **spec):
        req = yaml.safe_load(request_file(app).read_text())
        req["spec"].pop("repo", None)
        req["spec"].update(spec)
        return req

    def mains(self, req, cloud="aws"):
        return {str(f): c["main.tf"] for f, c in vend.tenant_files(req, f"requests/teams/{req['spec']['app']}.yaml", cloud)}

    def test_existing_repo_is_trusted_and_never_created(self):
        for f, main in self.mains(self.request("amla", repo="aml-agents")).items():
            with self.subTest(folder=f):
                self.assertRegex(main, r'\n  repo +  *= "aml-agents"')
                self.assertRegex(main, r"owns_repo +  *= false")
                self.assertRegex(main, r'team_slug +  *= "amla"')

    def test_without_one_vending_makes_a_repo_named_after_the_app(self):
        mains = self.mains(self.request("amla"))
        self.assertEqual(sum("owns_repo         = true" in m for m in mains.values()), 1)
        self.assertTrue(all('  repo              = "amla"' in m for m in mains.values()))

    def test_azure_and_gcp_refuse_it(self):
        for app, cloud in (("frda", "azure"), ("doca", "gcp")):
            with self.subTest(cloud=cloud):
                self.assertRaises(vend.VendError, self.mains, self.request(app, repo="some-repo"), cloud)

    def test_shared_platform_or_malformed_repo_is_refused(self):
        with tempfile.TemporaryDirectory() as d:
            (pathlib.Path(d) / "tcla.yaml").write_text(yaml.safe_dump(self.request("tcla", repo="travel-claims"), sort_keys=False))
            f = pathlib.Path(d) / "amla.yaml"
            for repo, ok in (("aml-agents", True), ("travel-claims", False), ("landing-zones", False), ("reef/aml-agents", False), ("*", False), ("Aml", False)):
                with self.subTest(repo=repo):
                    f.write_text(yaml.safe_dump(self.request("amla", repo=repo), sort_keys=False))
                    self.assertEqual(vend.validate(str(f)), ok)


def decommissioned(app, envs, close_after="2027-03-31"):
    req = yaml.safe_load(request_file(app).read_text())
    req["kind"] = "Decommission"
    req["decommission"] = {"environments": envs, "closeAfter": close_after, "reason": "Replaced by the new platform",
                           "finalBackup": "RITM0012999 final snapshot"}
    return req


class Decommission(unittest.TestCase):
    """A Decommission request reaches every cloud's modules, and can't strand a dependant."""

    def test_each_cloud_gets_the_start_date(self):
        for app, cloud in (("amla", "aws"), ("frda", "azure"), ("doca", "gcp")):
            with self.subTest(cloud=cloud):
                files = {str(f): c["main.tf"] for f, c in vend.tenant_files(decommissioned(app, ["prod"]), f"requests/teams/{app}.yaml", cloud)}
                prod = [m for f, m in files.items() if "/prod/" in f]
                dev = [m for f, m in files.items() if "/dev/" in f]
                self.assertTrue(prod and dev)
                self.assertTrue(all('"2027-03-01"' in m for m in prod), "start = closeAfter less the 30-day hold")
                self.assertTrue(all("decommission" not in m for m in dev), "environments that stay are untouched")
                for m in prod:
                    out = subprocess.run(["terraform", "fmt", "-check", "-"], input=m, capture_output=True, text=True)
                    self.assertEqual(out.returncode, 0, out.stdout)
                if cloud == "aws":
                    self.assertIn("decommission   = true", prod[0], "AWS removes the team's console access")

    def test_request_needs_reason_and_final_backup(self):
        for field in ("reason", "finalBackup"):
            with self.subTest(field=field), tempfile.TemporaryDirectory() as d:
                req = decommissioned("amla", ["prod"])
                del req["decommission"][field]
                f = pathlib.Path(d) / "amla.yaml"
                f.write_text(yaml.safe_dump(req, sort_keys=False))
                self.assertFalse(vend.validate(str(f)))

    def test_live_dependant_blocks_full_decommission(self):
        with tempfile.TemporaryDirectory() as d:
            f = pathlib.Path(d) / "amla.yaml"
            f.write_text(yaml.safe_dump(decommissioned("amla", ["dev", "test", "prod"]), sort_keys=False))
            user = yaml.safe_load((ROOT / "tests/requests/frda.yaml").read_text())
            user["spec"]["dependsOn"].append({"system": "amla", "cloud": "aws", "volume": "low"})
            (pathlib.Path(d) / "frda.yaml").write_text(yaml.safe_dump(user, sort_keys=False))
            self.assertIn("frda", vend.dependants_error(yaml.safe_load(f.read_text()), str(f)))
            self.assertFalse(vend.validate(str(f)))
            partial = decommissioned("amla", ["prod"])
            self.assertIsNone(vend.dependants_error(partial, str(f)), "retiring one environment leaves the app in service")
            (pathlib.Path(d) / "frda.yaml").write_text(yaml.safe_dump(decommissioned("frda", ["dev", "prod"]), sort_keys=False))
            self.assertIsNone(vend.dependants_error(yaml.safe_load(f.read_text()), str(f)), "a dependant being retired too doesn't block")


class WorkloadTypes(unittest.TestCase):
    """Every type vends in every cloud once pinned: account-level parts from the base, the workload from the type."""

    def setUp(self):
        self.saved = dict(vend.BLUEPRINT_VERSIONS)
        for t in ("ai-agent", "data-platform", "web-app"):
            for c in ("aws", "azure", "gcp"):
                vend.BLUEPRINT_VERSIONS[(t, c)] = "f" * 40

    def tearDown(self):
        vend.BLUEPRINT_VERSIONS.clear()
        vend.BLUEPRINT_VERSIONS.update(self.saved)

    def test_types_use_the_shared_base(self):
        req = yaml.safe_load((ROOT / "tests/requests/doca.yaml").read_text())
        for t in ("data-platform", "web-app"):
            for cloud, part in (("aws", "account"), ("azure", "subscription"), ("gcp", "project")):
                with self.subTest(type=t, cloud=cloud):
                    r = copy.deepcopy(req)
                    r["spec"]["workloadType"] = t
                    r["spec"].pop("agents", None)
                    main = next(f for f, c in vend.tenant_files(r, "tests/requests/doca.yaml", cloud) if "/prod/" in str(f))
                    files = dict(vend.tenant_files(r, "tests/requests/doca.yaml", cloud))[main]
                    self.assertIn(f"blueprints/base/{cloud}/{part}?ref=", files["main.tf"])
                    self.assertIn(f"blueprints/{t}/{cloud}/workload?ref=", files["main.tf"])
                    self.assertRegex(files["main.tf"], r'company += "bank"')
                    self.assertNotIn("agents ", files["main.tf"].split('module "workload"')[1])
                    for name in ("main.tf",):
                        out = subprocess.run(["terraform", "fmt", "-check", "-"], input=files[name], capture_output=True, text=True)
                        self.assertEqual(out.returncode, 0, name + out.stdout)

    def test_an_important_app_gets_melbourne_only_when_it_asks(self):
        r = yaml.safe_load(request_file("amla").read_text())
        prod = lambda: [region for env, region, *_ in vend.folders(r) if env == "prod"]
        self.assertEqual(prod(), ["sydney"])
        r["spec"]["regions"]["recovery"] = "melbourne"
        self.assertEqual(prod(), ["sydney", "melbourne"])
        r["spec"]["criticality"] = "standard"
        self.assertEqual(prod(), ["sydney"])

    def test_every_type_sits_on_the_shared_base(self):
        for cloud in ("aws", "azure", "gcp"):
            self.assertEqual(vend.base_source(cloud), f"{vend.SOURCE}/base/{cloud}")


def cli(*args):
    return subprocess.run([sys.executable, str(ROOT / "scripts/vend.py"), *args], cwd=ROOT, capture_output=True, text=True, timeout=300)


class Cli(unittest.TestCase):
    """The real command line: clean errors, a non-zero exit, and nothing written for a bad batch."""

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory(dir=ROOT)
        self.dir = pathlib.Path(self.tmp.name)
        self.tenant = {p: p.read_bytes() for p in (ROOT / "tenants/amla").rglob("*") if p.is_file() and ".terraform" not in p.parts}

    def tearDown(self):
        changed = [p for p, b in self.tenant.items() if not p.exists() or p.read_bytes() != b]
        for p in changed:
            p.write_bytes(self.tenant[p])
        self.tmp.cleanup()
        self.assertEqual(changed, [], "a refused batch wrote tenant files")

    def write(self, sub, name, text):
        f = self.dir / sub / name
        f.parent.mkdir(parents=True, exist_ok=True)
        f.write_text(text)
        return str(f)

    def changed_request(self, sub, email):
        req = yaml.safe_load((ROOT / "requests/teams/amla.yaml").read_text())
        req["spec"]["contacts"]["budget"] = [email]
        return self.write(sub, "amla.yaml", yaml.safe_dump(req, sort_keys=False))

    def assert_refused(self, out):
        self.assertNotEqual(out.returncode, 0, out.stdout)
        self.assertNotIn("Traceback", out.stderr)

    def test_malformed_requests_fail_cleanly(self):
        for text in ("apiVersion: v1\nspec: 3\n", "apiVersion: v1\nspec: null\n", "apiVersion: v1\nspec: []\n", "spec: [unclosed", ""):
            with self.subTest(text=text):
                f = self.write("m", "amla.yaml", text)
                for command in ("validate", "place", "generate"):
                    self.assert_refused(cli(command, f))

    def test_invalid_request_aborts_the_whole_batch(self):
        good = self.changed_request("a", "changed@reef.example.com")
        bad = self.write("a", "bad.yaml", "apiVersion: v1\nspec: 3\n")
        out = cli("generate", good, bad)
        self.assert_refused(out)
        self.assertIn("no tenant files written", out.stderr)

    def test_duplicate_requests_write_nothing(self):
        out = cli("generate", self.changed_request("a", "one@reef.example.com"), self.changed_request("b", "two@reef.example.com"))
        self.assert_refused(out)
        self.assertIn("requested by more than one file", out.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=1)
