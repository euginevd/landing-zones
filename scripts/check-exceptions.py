#!/usr/bin/env python3
"""Fails unless every entry in policies/exceptions/ is scoped, time-bound, traceable and in date (docs/standards/guardrails.md section 5)."""
import argparse
import datetime
import pathlib
import re
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIELDS = ("id", "control", "scope", "reason", "owner", "approved_by", "approved_on", "issue", "expires")
MAX_DAYS = 366
EXAMPLE = "EXC-0000"  # the schema example, never matched by any resource


def problems(e, name, today):
    missing = [k for k in FIELDS if e.get(k) in (None, "", [])]
    if missing:
        return [f"{name}: missing {', '.join(missing)}"]
    out = []
    if not re.fullmatch(r"EXC-[0-9]{4}", str(e["id"])) or not name.startswith(f"{e['id']}-"):
        out.append(f"{name}: id must be EXC-nnnn and match the file name")
    if "*" in str(e["scope"]) or str(e["scope"]).strip().lower() in {"all", "any", "everything"}:
        out.append(f"{name}: scope must name an account, subscription, project or resource, not a wildcard")
    if not {"platform", "security"} <= set(e["approved_by"]):
        out.append(f"{name}: approved_by needs platform and security")
    for k in ("approved_on", "expires"):
        if not isinstance(e[k], datetime.date):
            out.append(f"{name}: {k} must be a date (YYYY-MM-DD)")
    if out or e["id"] == EXAMPLE:
        return out
    if not isinstance(e["issue"], int) or e["issue"] < 1:
        out.append(f"{name}: issue must be the tracking issue number")
    if (e["expires"] - e["approved_on"]).days > MAX_DAYS:
        out.append(f"{name}: expires more than 12 months after approval; renew it instead")
    if e["expires"] < today:
        out.append(f"{name}: expired on {e['expires']}; renew or remove it")
    return out


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--dir", default=str(ROOT / "policies/exceptions"))
    a = p.parse_args()
    files = sorted(pathlib.Path(a.dir).glob("EXC-*.yaml"))
    errors = [m for f in files for m in problems(yaml.safe_load(f.read_text(encoding="utf-8")), f.name, datetime.date.today())]
    if errors:
        sys.exit("\n".join(errors))
    print(f"{len(files)} exceptions valid, none expired")


if __name__ == "__main__":
    main()
