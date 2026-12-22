#!/usr/bin/env python3
"""Chain of custody for incident evidence: hash at collection, a signed manifest, a custody log, and verify.

  custody.py collect --incident INC0012345 --by "A. Analyst" --cloud aws --account sec-forensics \\
      --file disk.raw --signer aws-kms --key alias/lz-evidence-custody            # writes disk.raw.custody.json
  custody.py collect ... --snapshot snap-0abc --checksum "sha256:..." --meta volume=vol-0abc
  custody.py handoff disk.raw.custody.json --action export-legal --by "A. Analyst" --to "Legal" --public-key custody.pem
  custody.py verify disk.raw.custody.json --file disk.raw --public-key custody.pem
  custody.py public-key --signer aws-kms --key alias/lz-evidence-custody --out custody.pem

Every signature is ECDSA P-256 over SHA-256 of the manifest's canonical JSON, made by the cloud key so the cloud logs
the signer: AWS KMS (kms:Sign), Azure Key Vault (keys/sign) or Cloud KMS (asymmetricSign), through each cloud's CLI.
Verify needs no cloud: it checks every signature in the history against a public key the verifier already trusts.
The local-test signer exists for the tests only; verify refuses it unless told otherwise.
Runbook: docs/runbooks/incident-response.md, "Preserve evidence". Standard library only.
"""
import argparse
import base64
import datetime
import hashlib
import json
import pathlib
import secrets
import shutil
import subprocess
import sys
import tempfile

SCHEMA = "lz-custody/1"
ALGORITHM = "ECDSA_P256_SHA256"
ACTIONS = ("collect", "copy", "analyse", "export-legal", "return", "other")

# ---- ECDSA P-256 (FIPS 186-5, SEC 2), enough to verify any cloud's signature and to sign in tests ----

P = 0xFFFFFFFF00000001000000000000000000000000FFFFFFFFFFFFFFFFFFFFFFFF
A = P - 3
B = 0x5AC635D8AA3A93E7B3EBBD55769886BC651D06B0CC53B0F63BCE3C3E27D2604B
N = 0xFFFFFFFF00000000FFFFFFFFFFFFFFFFBCE6FAADA7179E84F3B9CAC2FC632551
G = (0x6B17D1F2E12C4247F8BCE6E563A440F277037D812DEB33A0F4A13945D898C296,
     0x4FE342E2FE1A7F9B8EE7EB4A7C0F9E162BCE33576B315ECECBB6406837BF51F5)
# SubjectPublicKeyInfo header for an uncompressed P-256 point (id-ecPublicKey, prime256v1).
SPKI_PREFIX = bytes.fromhex("3059301306072a8648ce3d020106082a8648ce3d030107034200")


def _add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    (x1, y1), (x2, y2) = p1, p2
    if x1 == x2 and (y1 + y2) % P == 0:
        return None
    if p1 == p2:
        lam = (3 * x1 * x1 + A) * pow(2 * y1, -1, P) % P
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, P) % P
    x3 = (lam * lam - x1 - x2) % P
    return x3, (lam * (x1 - x3) - y1) % P


def _mul(k, point):
    result = None
    while k:
        if k & 1:
            result = _add(result, point)
        point = _add(point, point)
        k >>= 1
    return result


def _on_curve(point):
    x, y = point
    return 0 <= x < P and 0 <= y < P and (y * y - (x * x * x + A * x + B)) % P == 0


def ecdsa_verify(public_point, digest, r, s):
    if not (1 <= r < N and 1 <= s < N) or not _on_curve(public_point):
        return False
    e = int.from_bytes(digest, "big")
    w = pow(s, -1, N)
    point = _add(_mul(e * w % N, G), _mul(r * w % N, public_point))
    return point is not None and point[0] % N == r


def ecdsa_sign(private, digest):
    e = int.from_bytes(digest, "big")
    while True:
        k = secrets.randbelow(N - 1) + 1
        r = _mul(k, G)[0] % N
        s = pow(k, -1, N) * (e + r * private) % N
        if r and s:
            return r, s


# ---- Encodings: DER signatures, SPKI public keys, PEM ----

def _der_int(value):
    raw = value.to_bytes((value.bit_length() + 8) // 8, "big")
    return b"\x02" + bytes([len(raw)]) + raw


def der_signature(r, s):
    body = _der_int(r) + _der_int(s)
    return b"\x30" + bytes([len(body)]) + body


def parse_der_signature(der):
    """r and s from an ASN.1 DER ECDSA-Sig-Value; raises ValueError on anything else."""
    if len(der) < 8 or der[0] != 0x30 or der[1] != len(der) - 2:
        raise ValueError("signature is not a DER sequence")
    values, i = [], 2
    for _ in range(2):
        if der[i] != 0x02:
            raise ValueError("signature is not two DER integers")
        length = der[i + 1]
        values.append(int.from_bytes(der[i + 2:i + 2 + length], "big"))
        i += 2 + length
    if i != len(der):
        raise ValueError("trailing bytes after the signature")
    return values[0], values[1]


def raw_to_der(raw):
    """Key Vault returns ES256 signatures as r||s (JWA, RFC 7518 section 3.4); the manifest keeps DER like the others."""
    if len(raw) != 64:
        raise ValueError(f"expected a 64-byte ES256 signature, got {len(raw)} bytes")
    return der_signature(int.from_bytes(raw[:32], "big"), int.from_bytes(raw[32:], "big"))


def spki_from_point(point):
    return SPKI_PREFIX + b"\x04" + point[0].to_bytes(32, "big") + point[1].to_bytes(32, "big")


def point_from_spki(der):
    if not der.startswith(SPKI_PREFIX) or len(der) != len(SPKI_PREFIX) + 65 or der[len(SPKI_PREFIX)] != 4:
        raise ValueError("public key is not an uncompressed P-256 SubjectPublicKeyInfo")
    raw = der[len(SPKI_PREFIX) + 1:]
    return int.from_bytes(raw[:32], "big"), int.from_bytes(raw[32:], "big")


def pem_from_der(der):
    b64 = base64.b64encode(der).decode()
    return "-----BEGIN PUBLIC KEY-----\n" + "\n".join(b64[i:i + 64] for i in range(0, len(b64), 64)) + "\n-----END PUBLIC KEY-----\n"


def der_from_pem(pem):
    lines = [line.strip() for line in pem.strip().splitlines()]
    if not lines or lines[0] != "-----BEGIN PUBLIC KEY-----" or lines[-1] != "-----END PUBLIC KEY-----":
        raise ValueError("not a PEM public key")
    return base64.b64decode("".join(lines[1:-1]))


def b64_any(text):
    """Standard or URL-safe base64, padded or not."""
    text = text.strip().replace("-", "+").replace("_", "/")
    return base64.b64decode(text + "=" * (-len(text) % 4))


def key_fingerprint(spki_der):
    return "sha256:" + hashlib.sha256(spki_der).hexdigest()


# ---- Signers: one small class per cloud, each calling only that cloud's CLI ----

def _run(cmd):
    if shutil.which(cmd[0]) is None:
        raise SystemExit(f"{cmd[0]} CLI not found: install it, or sign on a workstation that has it")
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise SystemExit(f"{' '.join(cmd[:3])} failed: {proc.stderr.strip()}")
    return proc.stdout


class AwsKmsSigner:
    """AWS KMS Sign with MessageType DIGEST (aws kms sign); the signature comes back as base64 DER."""
    kind = "aws-kms"

    def __init__(self, key, region=None):
        self.key, self.region = key, region

    def _cli(self, *args):
        return ["aws", "kms", *args, "--key-id", self.key, "--output", "json"] + (["--region", self.region] if self.region else [])

    def sign(self, message):
        with tempfile.TemporaryDirectory() as tmp:
            digest = pathlib.Path(tmp, "digest")
            digest.write_bytes(hashlib.sha256(message).digest())
            out = _run(self._cli("sign", "--message", f"fileb://{digest}", "--message-type", "DIGEST",
                                 "--signing-algorithm", "ECDSA_SHA_256"))
        return base64.b64decode(json.loads(out)["Signature"])

    def public_key(self):
        return base64.b64decode(json.loads(_run(self._cli("get-public-key")))["PublicKey"])


class AzureKeyVaultSigner:
    """Key Vault sign with ES256 over a SHA-256 digest (az keyvault key sign); key is "<vault-name>/<key-name>"."""
    kind = "azure-kv"

    def __init__(self, key, region=None):
        self.vault, _, self.name = key.partition("/")
        if not self.vault or not self.name:
            raise SystemExit("--key for azure-kv is <vault-name>/<key-name>")
        self.key = key

    def sign(self, message):
        digest = base64.b64encode(hashlib.sha256(message).digest()).decode()
        out = json.loads(_run(["az", "keyvault", "key", "sign", "--vault-name", self.vault, "--name", self.name,
                               "--algorithm", "ES256", "--digest", digest, "--output", "json"]))
        return raw_to_der(b64_any(azure_signature_field(out)))

    def public_key(self):
        with tempfile.TemporaryDirectory() as tmp:
            pem = pathlib.Path(tmp, "key.pem")
            _run(["az", "keyvault", "key", "download", "--vault-name", self.vault, "--name", self.name,
                  "--encoding", "PEM", "--file", str(pem)])
            return der_from_pem(pem.read_text())


def azure_signature_field(out):
    """The CLI's JSON for a sign result; the REST API calls the signature "value". Confirm on the first live dry run."""
    for field in ("signature", "result", "value"):
        if isinstance(out.get(field), str):
            return out[field]
    raise SystemExit(f"az keyvault key sign returned no signature field: {sorted(out)}")


class GcpKmsSigner:
    """Cloud KMS asymmetricSign (gcloud kms asymmetric-sign); key is the full cryptoKeyVersions resource name."""
    kind = "gcp-kms"

    def __init__(self, key, region=None):
        parts = key.split("/")
        if len(parts) != 10 or parts[0::2] != ["projects", "locations", "keyRings", "cryptoKeys", "cryptoKeyVersions"]:
            raise SystemExit("--key for gcp-kms is projects/P/locations/L/keyRings/R/cryptoKeys/K/cryptoKeyVersions/V")
        self.key = key
        self.project, self.location, self.keyring, self.name, self.version = parts[1::2]

    def _where(self):
        return ["--key", self.name, "--keyring", self.keyring, "--location", self.location, "--project", self.project]

    def sign(self, message):
        with tempfile.TemporaryDirectory() as tmp:
            src, sig = pathlib.Path(tmp, "manifest"), pathlib.Path(tmp, "manifest.sig")
            src.write_bytes(message)
            _run(["gcloud", "kms", "asymmetric-sign", "--version", self.version, *self._where(),
                  "--digest-algorithm", "sha256", "--input-file", str(src), "--signature-file", str(sig)])
            return sig.read_bytes()

    def public_key(self):
        with tempfile.TemporaryDirectory() as tmp:
            pem = pathlib.Path(tmp, "key.pem")
            _run(["gcloud", "kms", "keys", "versions", "get-public-key", self.version, *self._where(),
                  "--output-file", str(pem)])
            return der_from_pem(pem.read_text())


class LocalTestSigner:
    """Tests only: a P-256 private key in a hex file. Verify refuses its manifests unless --allow-test-signer."""
    kind = "local-test"

    def __init__(self, key, region=None):
        self.key = key
        self.private = int(pathlib.Path(key).read_text().strip(), 16)

    def sign(self, message):
        return der_signature(*ecdsa_sign(self.private, hashlib.sha256(message).digest()))

    def public_key(self):
        return spki_from_point(_mul(self.private, G))


SIGNERS = {s.kind: s for s in (AwsKmsSigner, AzureKeyVaultSigner, GcpKmsSigner, LocalTestSigner)}


def make_signer(kind, key, region=None):
    if kind not in SIGNERS:
        raise SystemExit(f"unknown signer {kind}; one of {', '.join(SIGNERS)}")
    return SIGNERS[kind](key, region)


# ---- Manifest ----

def now():
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def canonical(body):
    return json.dumps(body, sort_keys=True, separators=(",", ":"), ensure_ascii=False).encode()


def unsigned(manifest, entries):
    """The manifest as it stood after its first `entries` custody entries, without the signature over it."""
    body = {k: v for k, v in manifest.items() if k != "signature"}
    body["custody"] = [{k: v for k, v in e.items() if k != "signature_before"} for e in manifest["custody"][:entries]]
    return body


def sign_manifest(manifest, signer):
    manifest["signature"] = base64.b64encode(signer.sign(canonical(unsigned(manifest, len(manifest["custody"]))))).decode()


def chain(manifest):
    """Each signature in the history with the bytes it signs: one per custody entry, the latest at the top level."""
    entries = manifest["custody"]
    steps = [(unsigned(manifest, i), entries[i].get("signature_before")) for i in range(1, len(entries))]
    return steps + [(unsigned(manifest, len(entries)), manifest.get("signature"))]


def collect(args):
    signer = make_signer(args.signer, args.key, args.region)
    if args.file:
        path = pathlib.Path(args.file)
        item = {"kind": "file", "name": path.name, "size": path.stat().st_size, "sha256": sha256_file(path)}
        out = pathlib.Path(args.out or f"{path}.custody.json")
    else:
        item = {"kind": "snapshot", "id": args.snapshot, "cloud_checksum": args.checksum, "metadata": dict(m.split("=", 1) for m in args.meta)}
        out = pathlib.Path(args.out or f"{args.snapshot}.custody.json")
    if out.exists():
        raise SystemExit(f"{out} exists: hand it off instead of collecting again")
    spki = signer.public_key()
    point_from_spki(spki)
    manifest = {
        "schema": SCHEMA,
        "incident": args.incident,
        "item": item,
        "source": {"cloud": args.cloud, "account": args.account},
        "signer": {"type": signer.kind, "key": signer.key, "algorithm": ALGORITHM, "public_key_sha256": key_fingerprint(spki)},
        "custody": [{"action": "collect", "by": args.by, "at": now(), "note": args.note or ""}],
    }
    sign_manifest(manifest, signer)
    out.write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{out}: {item.get('sha256') or item['cloud_checksum']} signed by {signer.kind} {signer.key}")
    print(f"For the incident: {args.incident} collect {item.get('name') or item['id']} by {args.by}, manifest {out.name}")
    return 0


def trusted_key(args, manifest):
    """The public key the verifier trusts: a PEM file kept apart from the evidence, or fetched from the cloud key."""
    if args.public_key:
        spki = der_from_pem(pathlib.Path(args.public_key).read_text())
    elif args.fetch_key:
        s = manifest["signer"]
        spki = make_signer(s["type"], s["key"]).public_key()
    else:
        raise SystemExit("give --public-key PEM or --fetch-key: a key read from the manifest itself proves nothing")
    if key_fingerprint(spki) != manifest["signer"]["public_key_sha256"]:
        raise ValueError("the trusted public key is not the key named in the manifest")
    return point_from_spki(spki)


def check(manifest, point, allow_test, file=None):
    """Problems found, empty when the manifest and every signature in its history hold."""
    if manifest.get("schema") != SCHEMA or manifest.get("signer", {}).get("algorithm") != ALGORITHM:
        return ["not a custody manifest this script can verify"]
    if manifest["signer"]["type"] == "local-test" and not allow_test:
        return ["signed by the local test signer, which is for tests only"]
    if not manifest.get("custody") or manifest["custody"][0].get("action") != "collect":
        return ["the custody log must start with the collection"]
    problems = []
    for i, (body, sig) in enumerate(chain(manifest), start=1):
        try:
            r, s = parse_der_signature(base64.b64decode(sig or ""))
            good = ecdsa_verify(point, hashlib.sha256(canonical(body)).digest(), r, s)
        except ValueError:
            good = False
        if not good:
            problems.append(f"signature {i} of {len(manifest['custody'])} does not match: the manifest changed after signing")
    if file is not None:
        item = manifest["item"]
        if item.get("sha256") is None:
            problems.append("the manifest records no SHA-256 for this item, so the file can't be checked against it")
        elif sha256_file(file) != item["sha256"]:
            problems.append(f"{file} does not match the SHA-256 recorded at collection")
    return problems


def load(path):
    return json.loads(pathlib.Path(path).read_text(encoding="utf-8"))


def verify(args):
    manifest = load(args.manifest)
    try:
        problems = check(manifest, trusted_key(args, manifest), args.allow_test_signer, args.file)
    except (ValueError, KeyError) as e:
        problems = [str(e)]
    if problems:
        for p in problems:
            print(f"FAIL  {p}")
        return 1
    item = manifest["item"]
    print(f"ok    {args.manifest}: {len(manifest['custody'])} custody entries, every signature holds")
    if args.file:
        print(f"ok    {args.file} matches SHA-256 {item['sha256']}")
    elif item["kind"] == "snapshot":
        print(f"note  snapshot {item['id']}: compare the cloud's checksum with {item['cloud_checksum']}")
    else:
        print("note  give --file to re-hash the evidence itself")
    return 0


def handoff(args):
    manifest = load(args.manifest)
    try:
        problems = check(manifest, trusted_key(args, manifest), args.allow_test_signer)
    except (ValueError, KeyError) as e:
        problems = [str(e)]
    if problems:
        print("\n".join(f"FAIL  {p}" for p in problems))
        print("Refusing to hand off a manifest that doesn't verify.")
        return 1
    s = manifest["signer"]
    signer = make_signer(s["type"], args.key or s["key"], args.region)
    if key_fingerprint(signer.public_key()) != s["public_key_sha256"]:
        raise SystemExit("hand-offs are signed with the key that signed the collection")
    manifest["custody"].append({"action": args.action, "by": args.by, "to": args.to or "", "at": now(), "note": args.note or "",
                                "signature_before": manifest["signature"]})
    sign_manifest(manifest, signer)
    pathlib.Path(args.manifest).write_text(json.dumps(manifest, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"{args.manifest}: {args.action} by {args.by} recorded and signed ({len(manifest['custody'])} entries)")
    print(f"For the incident: {manifest['incident']} {args.action} by {args.by}{' to ' + args.to if args.to else ''}, manifest {pathlib.Path(args.manifest).name}")
    return 0


def public_key(args):
    spki = make_signer(args.signer, args.key, args.region).public_key()
    point_from_spki(spki)
    pathlib.Path(args.out).write_text(pem_from_der(spki))
    print(f"{args.out}: {key_fingerprint(spki)}")
    return 0


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    sub = ap.add_subparsers(dest="command", required=True)

    def signer_args(p, required=True):
        if required:
            p.add_argument("--signer", required=True, choices=sorted(SIGNERS))
        p.add_argument("--key", required=required, help="AWS key ID, ARN or alias; Azure <vault>/<key>; GCP cryptoKeyVersions name")
        p.add_argument("--region", help="AWS region, if not the CLI default")

    def trust_args(p):
        p.add_argument("--public-key", help="PEM public key exported with `public-key` and kept apart from the evidence")
        p.add_argument("--fetch-key", action="store_true", help="fetch the public key from the cloud key named in the manifest")
        p.add_argument("--allow-test-signer", action="store_true", help=argparse.SUPPRESS)

    c = sub.add_parser("collect", help="hash a file or record a snapshot, and write a signed manifest")
    c.add_argument("--incident", required=True)
    c.add_argument("--by", required=True, help="the collector")
    c.add_argument("--cloud", required=True, choices=["aws", "azure", "gcp"])
    c.add_argument("--account", required=True, help="source account, subscription or project")
    what = c.add_mutually_exclusive_group(required=True)
    what.add_argument("--file")
    what.add_argument("--snapshot", help="snapshot ID, with --checksum and --meta as the cloud reports them")
    c.add_argument("--checksum", help="the cloud-reported checksum of the snapshot")
    c.add_argument("--meta", action="append", default=[], help="key=value from the cloud's snapshot metadata")
    c.add_argument("--note")
    c.add_argument("--out")
    signer_args(c)

    h = sub.add_parser("handoff", help="append a custody entry and sign again")
    h.add_argument("manifest")
    h.add_argument("--action", required=True, choices=ACTIONS[1:])
    h.add_argument("--by", required=True)
    h.add_argument("--to")
    h.add_argument("--note")
    signer_args(h, required=False)
    trust_args(h)

    v = sub.add_parser("verify", help="check every signature and, with --file, re-hash the evidence")
    v.add_argument("manifest")
    v.add_argument("--file")
    trust_args(v)

    k = sub.add_parser("public-key", help="export a signing key's public key as PEM")
    k.add_argument("--out", required=True)
    signer_args(k)

    args = ap.parse_args(argv)
    if args.command == "collect" and args.snapshot and not args.checksum:
        ap.error("--snapshot needs --checksum")
    return {"collect": collect, "handoff": handoff, "verify": verify, "public-key": public_key}[args.command](args)


if __name__ == "__main__":
    sys.exit(main())
