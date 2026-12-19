#!/usr/bin/env python3
"""Fails if an entry in policies/exceptions/ is missing a field or has expired."""
import datetime
import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
FIELDS = ("id", "control", "scope", "reason", "owner", "approved_by", "issue", "expires")

errors = []
files = sorted((ROOT / "policies/exceptions").glob("EXC-*.yaml"))
for f in files:
    e = yaml.safe_load(f.read_text(encoding="utf-8"))
    missing = [k for k in FIELDS if e.get(k) in (None, "", [])]
    if missing:
        errors.append(f"{f.name}: missing {', '.join(missing)}")
    elif not isinstance(e["expires"], datetime.date):
        errors.append(f"{f.name}: expires must be a date (YYYY-MM-DD)")
    elif e["expires"] < datetime.date.today():
        errors.append(f"{f.name}: expired on {e['expires']}; renew or remove it")
if errors:
    sys.exit("\n".join(errors))
print(f"{len(files)} exceptions valid, none expired")
