#!/usr/bin/env python3
"""CMDB callback after a decommission closes: tell ServiceNow which environments are gone, and retire the app when all are.

  cmdb.py retire --app amla --environments dev,prod --ticket RITM0012345 [--whole]

Calls the group's scripted REST endpoint (docs/guides/servicenow.md, step 4), which finds the business application by
app code, records the closed environments and, with --whole, sets it to Retired. Needs SN_INSTANCE, SN_TOKEN (OAuth bearer
for that endpoint only) and SN_RETIRE_PATH (the endpoint's path, for example /api/x_reef_lz/landing_zone/retire).
"""
import argparse
import datetime
import json
import os
import sys
import urllib.request


def http(method, path, body=None):
    req = urllib.request.Request(
        os.environ["SN_INSTANCE"].rstrip("/") + path, method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={"Authorization": f"Bearer {os.environ['SN_TOKEN']}", "Accept": "application/json", "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)["result"]


def retire(app, environments, ticket, whole, run_url="", call=http, today=None):
    body = {
        "app_code": app, "environments": environments, "ticket": ticket, "retired": whole,
        "closed_on": (today or datetime.date.today()).isoformat(), "run": run_url,
    }
    return call("POST", os.environ.get("SN_RETIRE_PATH", "/api/x_reef_lz/landing_zone/retire"), body)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    r = sub.add_parser("retire")
    r.add_argument("--app", required=True)
    r.add_argument("--environments", required=True, help="comma-separated")
    r.add_argument("--ticket", default="")
    r.add_argument("--whole", action="store_true", help="every environment is closed: retire the app")
    r.add_argument("--run-url", default="")
    a = p.parse_args()
    print(json.dumps(retire(a.app, a.environments.split(","), a.ticket, a.whole, a.run_url)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
