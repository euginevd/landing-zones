#!/usr/bin/env python3
"""Checks platform/azure/lib: archetypes exist, canary mirrors live, and policy architectures reuse the hierarchy."""
import json, pathlib, sys

LIB = pathlib.Path(__file__).resolve().parents[2] / "platform/azure/lib"
ALZ_ARCHETYPES = {"root", "platform", "management", "connectivity", "identity", "security",
                  "landing_zones", "corp", "online", "local", "sandbox", "decommissioned"}

def load(name):
    return json.loads((LIB / f"{name}.alz_architecture_definition.json").read_text())["management_groups"]

def shape(mgs, root):
    norm = lambda v: None if v is None else v.replace(root, "ROOT", 1)
    return {norm(m["id"]): (norm(m["parent_id"]), tuple(m["archetypes"])) for m in mgs}

errors = []
local = {json.loads(p.read_text())["name"] for p in [*LIB.glob("*.alz_archetype_definition.json"), *LIB.glob("*.alz_archetype_override.json")]}
for arch in ["bank-hierarchy", "bank-canary-hierarchy", "bank", "bank-canary"]:
    for m in load(arch):
        for a in m["archetypes"]:
            if a not in local | ALZ_ARCHETYPES:
                errors.append(f"{arch}: {m['id']} uses unknown archetype {a}")
if shape(load("bank-hierarchy"), "bank") != shape(load("bank-canary-hierarchy"), "bank-canary"):
    errors.append("canary hierarchy doesn't mirror live")
if shape(load("bank"), "bank") != shape(load("bank-canary"), "bank-canary"):
    errors.append("canary policy architecture doesn't mirror live")
for live, pol in [("bank-hierarchy", "bank"), ("bank-canary-hierarchy", "bank-canary")]:
    h = {m["id"]: m["parent_id"] for m in load(live)}
    p = {m["id"]: m["parent_id"] for m in load(pol)}
    if h != p or not all(m["exists"] for m in load(pol)):
        errors.append(f"{pol} must reuse every management group of {live} with exists: true")
AMBA = {"amba_root", "amba_platform", "amba_landing_zones", "amba_management", "amba_connectivity", "amba_identity"}
h = {m["id"]: m["parent_id"] for m in load("bank-hierarchy")}
for m in load("bank-amba"):
    if h.get(m["id"], "missing") != m["parent_id"] or not m["exists"] or not set(m["archetypes"]) <= AMBA:
        errors.append(f"bank-amba: {m['id']} must be an existing bank group with AMBA archetypes only")
print("\n".join(errors) or "ALZ library consistent")
sys.exit(1 if errors else 0)
