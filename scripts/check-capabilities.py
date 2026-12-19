#!/usr/bin/env python3
"""Checks policies/tooling/capabilities.yaml: every capability covers all three clouds, every evidence path exists,
required capabilities are built (or a recorded manual step) everywhere, and every connector in connectors.yaml has a capability."""
import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
caps = yaml.safe_load((ROOT / "policies/tooling/capabilities.yaml").read_text())["capabilities"]
connectors = yaml.safe_load((ROOT / "policies/tooling/connectors.yaml").read_text())
errors = []
for name, c in caps.items():
    for cloud in ("aws", "azure", "gcp"):
        entry = c.get(cloud)
        if not entry:
            errors.append(f"{name}: no {cloud} entry")
            continue
        if entry["status"] not in ("built", "vendor", "phase-two", "manual"):
            errors.append(f"{name}/{cloud}: unknown status {entry['status']}")
        if c["need"] == "required" and entry["status"] not in ("built", "manual"):
            errors.append(f"{name}/{cloud}: required capability is {entry['status']}")
        for path in entry.get("evidence", []):
            if not (ROOT / path).exists():
                errors.append(f"{name}/{cloud}: {path} doesn't exist")
used = {c["capability"] for c in list(connectors["connectors"].values()) + list(connectors["server_agents"].values())}
for u in sorted(used - set(caps)):
    errors.append(f"connectors.yaml names capability {u}, missing from capabilities.yaml")
print(*errors, sep="\n", file=sys.stderr) if errors else print(f"{len(caps)} capabilities hooked in across aws, azure and gcp")
sys.exit(1 if errors else 0)
