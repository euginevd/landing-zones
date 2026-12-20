#!/usr/bin/env python3
"""Retirement after the hold: list environments whose closeAfter has passed, then tidy the repo once they've closed.

  retire.py                 # markdown table of environments due to close
  retire.py --json          # the same as JSON, for the scheduled workflow
  retire.py --archive       # after the closing apply: remove their tenant folders, then trim or archive each request
LZ_TODAY=YYYY-MM-DD pins the date for tests. A whole app's request moves to requests/archive/; a partial one loses the closed environments.
"""
import argparse
import datetime
import importlib.util
import json
import pathlib
import shutil
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("vend", ROOT / "scripts/vend.py")
vend = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(vend)


def due(files):
    """One row per request whose decommission closeAfter is today or earlier."""
    rows = []
    for f in files:
        req, err = vend.load_request(f)
        dec = (req or {}).get("decommission")
        if err or not dec or "placement" not in req:
            continue
        close = datetime.date.fromisoformat(str(dec["closeAfter"]))
        if close > vend.today():
            continue
        spec, cloud, envs = req["spec"], req["placement"]["cloud"], dec["environments"]
        found = [f"tenants/{spec['app']}/{cloud}/{env}/{region}" for env, region, primary, _ in vend.folders(req)
                 if env in envs and (primary or cloud == "aws")]
        rows.append({
            "request": str(f), "app": spec["app"], "cloud": cloud, "environments": envs, "closeAfter": close.isoformat(),
            "ticket": req.get("metadata", {}).get("ticket"), "whole": set(envs) >= set(spec["environments"]), "folders": found,
        })
    return sorted(rows, key=lambda r: (r["closeAfter"], r["app"]))


def archive(row, root=ROOT):
    """Removes the closed tenant folders, then moves a whole app's request to requests/archive/ or drops the closed environments."""
    for folder in row["folders"]:
        shutil.rmtree(root / folder, ignore_errors=True)
        parent = (root / folder).parent
        while parent != root / "tenants" and parent.is_dir() and not any(parent.iterdir()):
            parent.rmdir()
            parent = parent.parent
    src = pathlib.Path(row["request"])
    text = src.read_text(encoding="utf-8")
    if row["whole"]:
        dst = root / "requests/archive" / src.name
        dst.parent.mkdir(parents=True, exist_ok=True)
        dst.write_text(f"# Retired {vend.today().isoformat()}: closed after the hold, tenant folders removed.\n" + text, encoding="utf-8")
        src.unlink()
        return dst
    req = yaml.safe_load(text)
    gone, spec = set(row["environments"]), req["spec"]
    spec["environments"] = [e for e in spec["environments"] if e not in gone]
    spec["budgetMonthlyAud"] = {e: v for e, v in spec["budgetMonthlyAud"].items() if e not in gone}
    if "sbx" in gone:
        spec.pop("sandboxExpires", None)
    history = req.setdefault("metadata", {}).setdefault("history", [])
    if req["metadata"].get("ticket") and req["metadata"]["ticket"] not in history:
        history.append(req["metadata"]["ticket"])
    del req["decommission"]
    req["kind"] = "Modify"
    header = "".join(line for line in text.splitlines(keepends=True)[:5] if line.startswith("#"))
    src.write_text(header + yaml.safe_dump(req, sort_keys=False, default_flow_style=None, width=200), encoding="utf-8")
    return src


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--json", action="store_true", help="print JSON instead of markdown")
    p.add_argument("--archive", action="store_true", help="remove closed tenant folders and trim or archive their requests")
    p.add_argument("files", nargs="*", help="request files (default requests/teams/*.yaml)")
    a = p.parse_args()
    files = a.files or sorted(str(f) for f in (ROOT / "requests/teams").glob("*.yaml"))
    rows = due(files)
    if a.archive:
        kept = [str(archive(r)) for r in rows if not r["whole"]]
        if kept and not vend.generate(kept, False):
            return 1
    if a.json:
        print(json.dumps(rows, indent=2))
    elif rows:
        print("| App | Cloud | Environments | Close after | Whole app | Ticket |\n| --- | --- | --- | --- | --- | --- |")
        for r in rows:
            print(f"| {r['app']} | {r['cloud']} | {', '.join(r['environments'])} | {r['closeAfter']} | {'yes' if r['whole'] else 'no'} | {r['ticket'] or ''} |")
    else:
        print("No environment is due to close.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
