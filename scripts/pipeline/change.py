#!/usr/bin/env python3
"""ServiceNow standard change for a production apply: raise it from the plan, wait until it's authorised, close it.

  change.py create --root R --plan plan.txt --pr 123 [--ticket RITM0012345]   # prints the change's sys_id
  change.py wait   --sys-id ID [--timeout 3600] [--interval 60]                 # exit 0 once authorised
  change.py close  --sys-id ID --result success|failed

Uses ServiceNow's Change Management REST API (sn_chg_rest, part of the base platform). Needs SN_INSTANCE
(https://reef.service-now.com), SN_TOKEN (OAuth bearer for the change endpoint only) and, for create,
SN_STANDARD_TEMPLATE (sys_id of the "Landing zone apply" standard change template).
"""
import argparse
import json
import os
import sys
import time
import urllib.request

# sn_chg_rest states: -5 New, -4 Assess, -3 Authorize, -2 Scheduled, -1 Implement, 0 Review, 3 Closed, 4 Canceled.
AUTHORISED = {"-2", "-1"}
REFUSED = {"0", "3", "4"}


def http(method, path, body=None):
    req = urllib.request.Request(
        os.environ["SN_INSTANCE"].rstrip("/") + path, method=method,
        data=None if body is None else json.dumps(body).encode(),
        headers={"Authorization": f"Bearer {os.environ['SN_TOKEN']}", "Accept": "application/json", "Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=30) as r:
        return json.load(r)["result"]


def field(result, name):
    v = result.get(name)
    return v.get("value") if isinstance(v, dict) else v


def is_production(root):
    """Platform layers are all production; a tenant folder is production when its environment is prod."""
    parts = root.split("/")
    return parts[0] == "platform" or (parts[0] == "tenants" and len(parts) > 3 and parts[3] == "prod")


def create(root, plan, pr, ticket, run_url, call=http):
    summary = plan[-3000:]
    body = {
        "short_description": f"Landing zone apply: {root}",
        "description": f"Pull request #{pr}{f', requested item {ticket}' if ticket else ''}.\nRun: {run_url}\n\nPlan summary:\n{summary}",
        "correlation_id": f"{root}#{pr}",
        "correlation_display": f"landing-zones PR #{pr}",
    }
    result = call("POST", f"/api/sn_chg_rest/change/standard/{os.environ['SN_STANDARD_TEMPLATE']}", body)
    return field(result, "sys_id"), field(result, "number")


def wait(sys_id, timeout, interval, call=http, sleep=time.sleep):
    """0 once authorised, 1 if refused or closed, 2 on timeout."""
    waited = 0
    while True:
        state = str(field(call("GET", f"/api/sn_chg_rest/change/{sys_id}"), "state"))
        if state in AUTHORISED:
            return 0
        if state in REFUSED:
            return 1
        if waited >= timeout:
            return 2
        sleep(interval)
        waited += interval


def close(sys_id, success, call=http):
    body = {"state": "3", "close_code": "successful" if success else "unsuccessful",
            "close_notes": "Applied by the pipeline." if success else "Apply failed; see the run."}
    state = str(field(call("GET", f"/api/sn_chg_rest/change/{sys_id}"), "state"))
    if state in REFUSED:
        return
    if state == "-2":
        call("PATCH", f"/api/sn_chg_rest/change/{sys_id}", {"state": "-1"})
    call("PATCH", f"/api/sn_chg_rest/change/{sys_id}", body)


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("create")
    c.add_argument("--root", required=True)
    c.add_argument("--plan", required=True, help="terraform show output of the plan")
    c.add_argument("--pr", required=True)
    c.add_argument("--ticket")
    c.add_argument("--run-url", default="")
    w = sub.add_parser("wait")
    w.add_argument("--sys-id", required=True)
    w.add_argument("--timeout", type=int, default=3600)
    w.add_argument("--interval", type=int, default=60)
    x = sub.add_parser("close")
    x.add_argument("--sys-id", required=True)
    x.add_argument("--result", choices=["success", "failed"], required=True)
    a = p.parse_args()
    if a.cmd == "create":
        sys_id, number = create(a.root, open(a.plan, encoding="utf-8").read(), a.pr, a.ticket, a.run_url)
        print(json.dumps({"sys_id": sys_id, "number": number}))
        return 0
    if a.cmd == "wait":
        code = wait(a.sys_id, a.timeout, a.interval)
        print({0: "authorised", 1: "refused or closed", 2: "not authorised in time"}[code])
        return code
    close(a.sys_id, a.result == "success")
    return 0


if __name__ == "__main__":
    sys.exit(main())
