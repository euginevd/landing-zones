#!/usr/bin/env python3
"""Terraform root folders a change touches, in apply order, as a GitHub Actions matrix.

  roots.py --base origin/main     # roots changed since base (a changed module or blueprint touches every root using it)
  roots.py --all                  # every root
"""
import argparse
import json
import pathlib
import re
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[2]
REGION_ORDER = {"sydney": 0, "melbourne": 1, "singapore": 2}


def roots():
    found = set()
    for f in ROOT.glob("platform/**/versions.tf"):
        if ".terraform" not in f.parts:
            found.add(f.parent.relative_to(ROOT))
    for f in ROOT.glob("tenants/**/versions.tf"):
        if ".terraform" not in f.parts:
            found.add(f.parent.relative_to(ROOT))
    return found


def cloud(path):
    parts = path.parts
    if parts[0] == "platform":
        return "azure" if parts[1] == "shared" else parts[1]
    return parts[-3]  # tenants/<app>/<cloud>/<env>/<region>


def order(path):
    # Layers in number order; Sydney first in a layer, as other regions read its state; tenants last.
    layer = 5 if path.parts[:2] == ("platform", "shared") else next((int(m.group(1)) for p in path.parts if (m := re.match(r"^(\d\d)-", p))), 99)
    region = next((REGION_ORDER[p] for p in path.parts if p in REGION_ORDER), 0)
    return (path.parts[0] == "tenants", layer, region, str(path))


def uses(root, changed):
    """True if the root's folder changed, or it calls a changed local module or blueprint, directly or through another module."""
    if any(c.is_relative_to(root) for c in changed):
        return True
    shared = {"/".join(c.parts[:3]) for c in changed if c.parts[0] in ("modules", "blueprints", "policies")}
    seen, queue = set(), [ROOT / root]
    while queue:
        folder = queue.pop()
        if folder in seen:
            continue
        seen.add(folder)
        text = " ".join(p.read_text(encoding="utf-8") for p in folder.glob("*.tf"))
        if any(s.split("/", 1)[1] in text for s in shared):
            return True
        queue += [(folder / s).resolve() for s in re.findall(r'source\s*=\s*"(\.{1,2}/[^"]+)"', text)]
    return False


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    g = p.add_mutually_exclusive_group(required=True)
    g.add_argument("--base")
    g.add_argument("--all", action="store_true")
    a = p.parse_args()
    selected = roots()
    if a.base:
        out = subprocess.run(["git", "diff", "--name-only", f"{a.base}...HEAD"], capture_output=True, text=True, check=True, cwd=ROOT)
        changed = [pathlib.Path(l) for l in out.stdout.split()]
        selected = {r for r in selected if uses(r, changed)}
    print(json.dumps({"include": [{"root": r.as_posix(), "cloud": cloud(r)} for r in sorted(selected, key=order)]}))


if __name__ == "__main__":
    main()
