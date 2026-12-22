"""Tests for scripts/custody.py: a signed manifest verifies, and one changed byte anywhere fails it. Run by policy-test.sh."""
import base64
import contextlib
import hashlib
import importlib.util
import io
import json
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("custody", ROOT / "scripts/custody.py")
custody = importlib.util.module_from_spec(spec)
spec.loader.exec_module(custody)

PRIVATE = int.from_bytes(hashlib.sha256(b"lz custody test key").digest(), "big") % custody.N


def run(*argv):
    out = io.StringIO()
    with contextlib.redirect_stdout(out):
        code = custody.main([str(a) for a in argv])
    return code, out.getvalue()


class Custody(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.dir = pathlib.Path(self.tmp.name)
        self.key = self.dir / "test-key.hex"
        self.key.write_text(f"{PRIVATE:064x}")
        self.evidence = self.dir / "disk.raw"
        self.evidence.write_bytes(b"\x00evidence image\xff" * 4096)
        self.manifest = self.dir / "disk.raw.custody.json"
        self.pem = self.dir / "custody.pem"
        self.pem.write_text(custody.pem_from_der(custody.spki_from_point(custody._mul(PRIVATE, custody.G))))

    def tearDown(self):
        self.tmp.cleanup()

    def collect(self):
        code, _ = run("collect", "--incident", "INC0012345", "--by", "A. Analyst", "--cloud", "aws", "--account", "sec-forensics",
                      "--file", self.evidence, "--signer", "local-test", "--key", self.key)
        self.assertEqual(code, 0)

    def verify(self, *extra):
        return run("verify", self.manifest, "--public-key", self.pem, "--allow-test-signer", *extra)

    def handoff(self, action, to):
        return run("handoff", self.manifest, "--action", action, "--by", "A. Analyst", "--to", to, "--key", self.key,
                   "--public-key", self.pem, "--allow-test-signer")

    def edit(self, change):
        m = json.loads(self.manifest.read_text())
        change(m)
        self.manifest.write_text(json.dumps(m, indent=2))

    def test_collect_then_verify_passes(self):
        self.collect()
        m = json.loads(self.manifest.read_text())
        self.assertEqual(m["item"]["sha256"], hashlib.sha256(self.evidence.read_bytes()).hexdigest())
        self.assertEqual([m["incident"], m["source"]["account"], m["custody"][0]["by"]], ["INC0012345", "sec-forensics", "A. Analyst"])
        self.assertTrue(m["custody"][0]["at"].endswith("Z"))
        code, out = self.verify("--file", self.evidence)
        self.assertEqual(code, 0, out)

    def test_one_byte_changed_in_the_evidence_fails(self):
        self.collect()
        data = bytearray(self.evidence.read_bytes())
        data[1000] ^= 0x01
        self.evidence.write_bytes(bytes(data))
        code, out = self.verify("--file", self.evidence)
        self.assertEqual(code, 1)
        self.assertIn("does not match the SHA-256", out)

    def test_tampered_manifest_fails(self):
        self.collect()
        for change in (lambda m: m.update(incident="INC0099999"),
                       lambda m: m["item"].update(sha256="0" * 64),
                       lambda m: m["custody"][0].update(by="Someone Else"),
                       lambda m: m.update(signature=base64.b64encode(b"\x30\x06\x02\x01\x01\x02\x01\x01").decode())):
            self.setUp_manifest_again()
            self.edit(change)
            code, out = self.verify()
            self.assertEqual(code, 1, change)
            self.assertIn("FAIL", out)

    def setUp_manifest_again(self):
        self.manifest.unlink()
        self.collect()

    def test_one_byte_changed_in_the_manifest_fails(self):
        self.collect()
        raw = bytearray(self.manifest.read_bytes())
        i = raw.index(b"A. Analyst")
        raw[i] = ord("B")
        self.manifest.write_bytes(bytes(raw))
        self.assertEqual(self.verify()[0], 1)

    def test_handoff_keeps_history(self):
        self.collect()
        self.assertEqual(self.handoff("analyse", "IR team")[0], 0)
        self.assertEqual(self.handoff("export-legal", "Legal")[0], 0)
        m = json.loads(self.manifest.read_text())
        self.assertEqual([e["action"] for e in m["custody"]], ["collect", "analyse", "export-legal"])
        self.assertEqual(self.verify("--file", self.evidence)[0], 0)
        # Rewriting an earlier step breaks every signature since, even after the top one is re-made.
        self.edit(lambda m: m["custody"][1].update(to="Someone Else"))
        code, out = self.verify()
        self.assertEqual(code, 1)
        self.assertIn("signature 2 of 3", out)

    def test_dropping_a_handoff_fails(self):
        self.collect()
        self.handoff("analyse", "IR team")
        self.handoff("export-legal", "Legal")
        self.edit(lambda m: m["custody"].pop(1))
        self.assertEqual(self.verify()[0], 1)

    def test_handoff_refuses_a_broken_manifest(self):
        self.collect()
        self.edit(lambda m: m.update(incident="INC0099999"))
        code, out = self.handoff("analyse", "IR team")
        self.assertEqual(code, 1)
        self.assertEqual(len(json.loads(self.manifest.read_text())["custody"]), 1)

    def test_another_key_fails(self):
        self.collect()
        other = custody.spki_from_point(custody._mul(PRIVATE + 1, custody.G))
        self.pem.write_text(custody.pem_from_der(other))
        code, out = self.verify()
        self.assertEqual(code, 1)
        self.assertIn("not the key named in the manifest", out)

    def test_verify_needs_a_trusted_key(self):
        self.collect()
        with self.assertRaises(SystemExit):
            run("verify", self.manifest, "--allow-test-signer")

    def test_test_signer_is_refused_outside_tests(self):
        self.collect()
        code, out = run("verify", self.manifest, "--public-key", self.pem)
        self.assertEqual(code, 1)
        self.assertIn("for tests only", out)

    def test_snapshot_records_the_cloud_checksum(self):
        self.manifest = self.dir / "snap-0abc.custody.json"
        code, _ = run("collect", "--incident", "INC0012345", "--by", "A. Analyst", "--cloud", "aws", "--account", "sec-forensics",
                      "--snapshot", "snap-0abc", "--checksum", "sha256:feed", "--meta", "volume=vol-0abc", "--signer", "local-test",
                      "--key", self.key, "--out", self.manifest)
        self.assertEqual(code, 0)
        m = json.loads(self.manifest.read_text())
        self.assertEqual(m["item"], {"kind": "snapshot", "id": "snap-0abc", "cloud_checksum": "sha256:feed", "metadata": {"volume": "vol-0abc"}})
        code, out = self.verify()
        self.assertEqual(code, 0)
        self.assertIn("compare the cloud's checksum", out)
        self.edit(lambda m: m["item"].update(cloud_checksum="sha256:beef"))
        self.assertEqual(self.verify()[0], 1)


class CloudSigners(unittest.TestCase):
    """Each cloud signer's CLI call, answered by a fake CLI that signs with the test key the way that cloud returns it."""

    def setUp(self):
        self.calls = []
        self.real_run = custody._run
        self.spki = custody.spki_from_point(custody._mul(PRIVATE, custody.G))

    def tearDown(self):
        custody._run = self.real_run

    def arg(self, cmd, flag):
        return cmd[cmd.index(flag) + 1]

    def sign_digest(self, digest):
        return custody.ecdsa_sign(PRIVATE, digest)

    def check(self, signer):
        message = b'{"incident":"INC0012345"}'
        r, s = custody.parse_der_signature(signer.sign(message))
        point = custody.point_from_spki(signer.public_key())
        self.assertTrue(custody.ecdsa_verify(point, hashlib.sha256(message).digest(), r, s))

    def test_aws_kms(self):
        def fake(cmd):
            self.calls.append(cmd)
            if cmd[2] == "sign":
                digest = pathlib.Path(self.arg(cmd, "--message").removeprefix("fileb://")).read_bytes()
                return json.dumps({"Signature": base64.b64encode(custody.der_signature(*self.sign_digest(digest))).decode()})
            return json.dumps({"PublicKey": base64.b64encode(self.spki).decode()})
        custody._run = fake
        self.check(custody.AwsKmsSigner("alias/lz-evidence-custody"))
        sign = self.calls[0]
        self.assertEqual(sign[:3], ["aws", "kms", "sign"])
        self.assertEqual([self.arg(sign, f) for f in ("--message-type", "--signing-algorithm", "--key-id")], ["DIGEST", "ECDSA_SHA_256", "alias/lz-evidence-custody"])
        self.assertEqual(self.calls[1][:3], ["aws", "kms", "get-public-key"])

    def test_azure_key_vault(self):
        def fake(cmd):
            self.calls.append(cmd)
            if cmd[3] == "sign":
                r, s = self.sign_digest(base64.b64decode(self.arg(cmd, "--digest")))
                raw = r.to_bytes(32, "big") + s.to_bytes(32, "big")
                return json.dumps({"kid": "https://kv-lz-forensics-syd.vault.azure.net/keys/evidence-custody/1", "signature": base64.urlsafe_b64encode(raw).decode().rstrip("=")})
            pathlib.Path(self.arg(cmd, "--file")).write_text(custody.pem_from_der(self.spki))
            return ""
        custody._run = fake
        self.check(custody.AzureKeyVaultSigner("kv-lz-forensics-syd/evidence-custody"))
        sign = self.calls[0]
        self.assertEqual(sign[:4], ["az", "keyvault", "key", "sign"])
        self.assertEqual([self.arg(sign, f) for f in ("--algorithm", "--vault-name", "--name")], ["ES256", "kv-lz-forensics-syd", "evidence-custody"])
        self.assertEqual(self.arg(self.calls[1], "--encoding"), "PEM")

    def test_gcp_kms(self):
        def fake(cmd):
            self.calls.append(cmd)
            if cmd[2] == "asymmetric-sign":
                digest = hashlib.sha256(pathlib.Path(self.arg(cmd, "--input-file")).read_bytes()).digest()
                pathlib.Path(self.arg(cmd, "--signature-file")).write_bytes(custody.der_signature(*self.sign_digest(digest)))
            else:
                pathlib.Path(self.arg(cmd, "--output-file")).write_text(custody.pem_from_der(self.spki))
            return ""
        custody._run = fake
        self.check(custody.GcpKmsSigner("projects/reef-sec-forensics/locations/australia-southeast1/keyRings/kr-evidence-custody-syd/cryptoKeys/evidence-custody/cryptoKeyVersions/1"))
        sign = self.calls[0]
        self.assertEqual([self.arg(sign, f) for f in ("--version", "--key", "--keyring", "--location", "--project", "--digest-algorithm")],
                         ["1", "evidence-custody", "kr-evidence-custody-syd", "australia-southeast1", "reef-sec-forensics", "sha256"])
        self.assertEqual(self.calls[1][:5], ["gcloud", "kms", "keys", "versions", "get-public-key"])

    def test_bad_key_names_refused(self):
        with self.assertRaises(SystemExit):
            custody.AzureKeyVaultSigner("evidence-custody")
        with self.assertRaises(SystemExit):
            custody.GcpKmsSigner("projects/p/locations/l/keyRings/r/cryptoKeys/k")


if __name__ == "__main__":
    unittest.main()
