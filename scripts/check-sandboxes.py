#!/usr/bin/env python3
"""Sandbox expiry: list sandboxes due within 14 days or past their date, and raise a Decommission for expired ones.

  check-sandboxes.py                     # markdown table of due and expired sandboxes
  check-sandboxes.py --json              # the same as JSON, for the scheduled workflow
  check-sandboxes.py --raise             # also adds sbx to decommission in each expired request file
LZ_TODAY=YYYY-MM-DD pins the date for tests. Exit 0 whatever it finds; the workflow acts on the output.
"""
import argparse
import datetime
import importlib.util
import json
import pathlib
import re
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("vend", ROOT / "scripts/vend.py")
vend = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(vend)

WARN_DAYS = 14
HOLD_DAYS = 30  # closeAfter: the account is suspended now and closed after the platform's 30-day hold


def sandboxes(files):
    """(path, request, expiry) for each request with a live sbx environment."""
    for f in files:
        req, err = vend.load_request(f)
        if err or "sbx" not in req.get("spec", {}).get("environments", []):
            continue
        if "sbx" in req.get("decommission", {}).get("environments", []):
            continue
        yield f, req, datetime.date.fromisoformat(str(req["spec"]["sandboxExpires"]))


def report(files):
    today = vend.today()
    rows = []
    for f, req, expires in sandboxes(files):
        days = (expires - today).days
        if days > WARN_DAYS:
            continue
        spec = req["spec"]
        rows.append({
            "request": str(f), "app": spec["app"], "owner": spec["owner"], "team": spec["contacts"]["team"],
            "expires": expires.isoformat(), "days": days, "status": "expired" if days < 0 else "due",
        })
    return sorted(rows, key=lambda r: (r["days"], r["app"]))


def raise_decommission(path):
    """Adds sbx to the request's decommission block, as a text edit when the request has none so the file keeps its layout."""
    text = pathlib.Path(path).read_text(encoding="utf-8")
    req = yaml.safe_load(text)
    close = (vend.today() + datetime.timedelta(days=HOLD_DAYS)).isoformat()
    old = req.get("decommission") or {"environments": [], "closeAfter": close}
    reason = old.get("reason") or f"Sandbox expired on {req['spec'].get('sandboxExpires')} and wasn't renewed"
    backup = old.get("finalBackup") or "none: sandbox data isn't kept"
    envs = sorted(set(old["environments"]) | {"sbx"}, key=["sbx", "dev", "test", "prod"].index)
    close = max(str(old["closeAfter"]), close)
    kind = "Decommission" if set(envs) >= set(req["spec"]["environments"]) else ("Modify" if req["kind"] == "Create" else req["kind"])
    if "decommission" in req:
        header = "".join(line for line in text.splitlines(keepends=True)[:5] if line.startswith("#"))
        req.update(kind=kind, decommission={"environments": envs, "closeAfter": close, "reason": reason, "finalBackup": backup})
        text = header + yaml.safe_dump(req, sort_keys=False, default_flow_style=None, width=200)
    else:
        text = re.sub(r"^kind: .*$", f"kind: {kind}", text, count=1, flags=re.M)
        text = text.rstrip("\n") + (f"\ndecommission:\n  environments: [{', '.join(envs)}]\n  closeAfter: '{close}'\n"
                                     f"  reason: {json.dumps(reason)}\n  finalBackup: {json.dumps(backup)}\n")
    pathlib.Path(path).write_text(text, encoding="utf-8")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--json", action="store_true", help="print JSON instead of markdown")
    p.add_argument("--raise", dest="raise_", action="store_true", help="add sbx to decommission in expired requests")
    p.add_argument("files", nargs="*", help="request files (default requests/teams/*.yaml)")
    a = p.parse_args()
    files = a.files or sorted(str(f) for f in (ROOT / "requests/teams").glob("*.yaml"))
    rows = report(files)
    if a.raise_:
        for r in rows:
            if r["status"] == "expired":
                raise_decommission(r["request"])
    if a.json:
        print(json.dumps(rows, indent=2))
    elif rows:
        print("| App | Owner | Expires | Days left | Status |\n| --- | --- | --- | --- | --- |")
        for r in rows:
            print(f"| {r['app']} | {r['owner']} | {r['expires']} | {r['days']} | {r['status']} |")
    else:
        print(f"No sandbox expires in the next {WARN_DAYS} days.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
