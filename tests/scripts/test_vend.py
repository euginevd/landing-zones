"""Regression tests for scripts/vend.py: unsafe values and malformed requests. Run by policy-test.sh."""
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


class Hcl(unittest.TestCase):
    def test_strings_cannot_interpolate_or_break_out(self):
        self.assertEqual(vend.hcl('a"b\\c\nd'), '"a\\"b\\\\c\\nd"')
        self.assertEqual(vend.hcl("x${var.secret}@bank.example.com"), '"x$${var.secret}@bank.example.com"')
        self.assertEqual(vend.hcl("%{ if true }x%{ endif }"), '"%%{ if true }x%%{ endif }"')

    def test_lists_and_scalars(self):
        self.assertEqual(vend.hcl(["a", "b"]), '["a", "b"]')
        self.assertEqual(vend.hcl(True), "true")
        self.assertEqual(vend.hcl(2000), "2000")


class Requests(unittest.TestCase):
    def check(self, text, expect_ok=False):
        with tempfile.TemporaryDirectory() as d:
            f = pathlib.Path(d) / "aml-agents.yaml"
            f.write_text(text)
            self.assertEqual(vend.validate(str(f)), expect_ok)

    def test_malformed_yaml_empty_and_scalars_are_refused(self):
        for text in ("spec: [unclosed", "", "just a string\n", "- a\n- b\n", "spec: 3\n"):
            with self.subTest(text=text):
                self.check(text)

    def test_unsafe_email_is_encoded_in_generated_hcl(self):
        req = yaml.safe_load((ROOT / "requests/teams/aml-agents.yaml").read_text())
        bad = copy.deepcopy(req)
        bad["spec"]["contacts"]["budget"] = ['x${file("/etc/passwd")}"@bank.example.com']
        files = dict(vend.tenant_files(bad, "requests/teams/aml-agents.yaml", "aws"))
        main = next(iter(files.values()))["main.tf"]
        self.assertIn('"x$${file(\\"/etc/passwd\\")}\\"@bank.example.com"', main)
        out = subprocess.run(["terraform", "fmt", "-check", "-"], input=main, capture_output=True, text=True)
        self.assertEqual(out.returncode, 0, out.stderr)


if __name__ == "__main__":
    unittest.main(verbosity=1)
