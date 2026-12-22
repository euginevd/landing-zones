#!/usr/bin/env python3
"""Terraform folders affected by the changes since a base commit, for scripts/check.sh --changed.

A folder is affected when a file in it changes, when a local module it calls is affected, or when a
non-Terraform file it reads changes (policies, templates, migrations, test mocks). Deleted and renamed
files count on both sides. scripts/vend.py affects every tenant it generates, and a change to the check
itself affects every folder."""
import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True).stdout.strip())
CHECK = {"scripts/check.sh", "scripts/affected.py", ".github/workflows/terraform.yml"}
TREES = ("modules", "blueprints", "platform", "tenants")
REF = re.compile(r'"((?:\$\{path\.(?:module|root)\}/)?(?:\.\./)+[^"$]*)"')
SOURCE = re.compile(r'source\s*=\s*"(\.{1,2}/[^"]+)"')


def git(*args):
    out = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"git {' '.join(args)} failed: {out.stderr.strip()}")
    return out.stdout.splitlines()


def folders():
    found = set()
    for tree in TREES:
        for f in (ROOT / tree).rglob("*.tf"):
            parts = f.relative_to(ROOT).parts
            if ".terraform" not in parts and "tests" not in parts and "examples" not in parts:
                found.add(f.parent.relative_to(ROOT).as_posix())
    return found


def resolve(folder, ref):
    ref = re.sub(r"^\$\{path\.(module|root)\}/", "", ref)
    return pathlib.PurePosixPath(pathlib.Path(ROOT / folder / ref).resolve().relative_to(ROOT).as_posix()).as_posix()


def main(base):
    tf = folders()
    reads, calls = {}, {}
    for d in tf:
        files = [p for p in (ROOT / d).glob("*.tf")] + list((ROOT / d / "tests").glob("*.hcl"))
        text = "\n".join(p.read_text(errors="ignore") for p in files)
        calls[d] = {resolve(d, s) for s in SOURCE.findall(text)}
        reads[d] = set()
        for r in REF.findall(text):
            try:
                reads[d].add(resolve(d, r))
            except ValueError:
                pass
        reads[d] |= {resolve(f"{d}/tests", r) for t in (ROOT / d / "tests").glob("*.hcl") for r in REF.findall(t.read_text(errors="ignore")) if "mocks" in r}

    changed = set(git("diff", "--name-only", "--no-renames", base)) | set(git("ls-files", "--others", "--exclude-standard"))
    hit = set()
    for c in changed:
        p = pathlib.PurePosixPath(c)
        owner = next((a.as_posix() for a in [p.parent, *p.parent.parents] if a.as_posix() in tf), None)
        if owner:
            hit.add(owner)
        for d in tf:
            if any(c == r or c.startswith(r.rstrip("/") + "/") for r in reads[d] | calls[d]):
                hit.add(d)
        if c in CHECK:
            hit |= tf
        if c == "scripts/vend.py":
            hit |= {d for d in tf if d.startswith("tenants/")}
    while True:
        more = {d for d in tf if calls[d] & hit} - hit
        if not more:
            break
        hit |= more
    for d in sorted(d for d in hit if (ROOT / d).is_dir()):
        print(d)


def default_base():
    for ref in ("origin/main", "main"):
        out = subprocess.run(["git", "merge-base", "HEAD", ref], cwd=ROOT, capture_output=True, text=True)
        if out.returncode == 0:
            return out.stdout.strip()
    return "HEAD~1"


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else default_base())
