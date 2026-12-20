#!/usr/bin/env python3
"""Yearly owner attestation: which vended apps are due, overdue, escalated or orphaned (docs/standards/attestation.md).

  check-attestation.py                         # markdown table from requests/teams/*.yaml
  check-attestation.py --json                  # the same as JSON, for the scheduled workflow
  check-attestation.py --cmdb apps.json        # also flags apps the CMDB lists as retired, or doesn't list at all
apps.json is the CMDB export: {"amla": "operational", "olda": "retired", ...}. LZ_TODAY=YYYY-MM-DD pins the date for tests.
"""
import argparse
import datetime
import json
import os
import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
YEAR = 365
DUE_DAYS = 30       # ask the owner this many days before the year is up
ESCALATE_DAYS = 30  # no answer this long after the due date escalates to the cost centre owner


def today():
    return datetime.date.fromisoformat(os.environ["LZ_TODAY"]) if os.environ.get("LZ_TODAY") else datetime.date.today()


def status(attested, now):
    """(status, due date). Never attested counts as overdue since today."""
    if attested is None:
        return "overdue", now
    due = attested + datetime.timedelta(days=YEAR)
    if now > due + datetime.timedelta(days=ESCALATE_DAYS):
        return "escalate", due
    if now > due:
        return "overdue", due
    if now >= due - datetime.timedelta(days=DUE_DAYS):
        return "due", due
    return "current", due


def report(files, cmdb=None):
    now, rows = today(), []
    for f in files:
        req = yaml.safe_load(pathlib.Path(f).read_text(encoding="utf-8"))
        if not isinstance(req, dict) or req.get("kind") == "Decommission":
            continue
        spec, meta = req["spec"], req["metadata"]
        attested = meta.get("attestedOn")
        attested = datetime.date.fromisoformat(str(attested)) if attested else None
        state, due = status(attested, now)
        if cmdb is not None and cmdb.get(spec["app"], "missing") in ("retired", "missing"):
            state = "orphaned"
        if state == "current":
            continue
        rows.append({
            "request": str(f), "app": spec["app"], "owner": spec["owner"], "approver": meta["approvedBy"],
            "costCentre": spec["costCentre"], "attestedOn": attested.isoformat() if attested else None,
            "due": due.isoformat(), "status": state,
        })
    order = ["orphaned", "escalate", "overdue", "due"]
    return sorted(rows, key=lambda r: (order.index(r["status"]), r["due"], r["app"]))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--json", action="store_true", help="print JSON instead of markdown")
    p.add_argument("--cmdb", help="CMDB export: JSON object of app code to status")
    p.add_argument("files", nargs="*", help="request files (default requests/teams/*.yaml)")
    a = p.parse_args()
    files = a.files or sorted(str(f) for f in (ROOT / "requests/teams").glob("*.yaml"))
    cmdb = json.loads(pathlib.Path(a.cmdb).read_text()) if a.cmdb else None
    rows = report(files, cmdb)
    if a.json:
        print(json.dumps(rows, indent=2))
    elif rows:
        print("| App | Owner | Approver | Last attested | Due | Status |\n| --- | --- | --- | --- | --- | --- |")
        for r in rows:
            print(f"| {r['app']} | {r['owner']} | {r['approver']} | {r['attestedOn'] or 'never'} | {r['due']} | {r['status']} |")
    else:
        print("Every app is attested for this year.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
