#!/usr/bin/env python3
"""Post-deploy verification of one tenant folder, from its state after apply (docs/spec/delivery.md, Verify).

  terraform -chdir=<root> plan -refresh-only -detailed-exitcode   # exit 0: the state matches the cloud
  terraform -chdir=<root> show -json > state.json
  verify-tenant.py <root> state.json            # markdown for the ticket; exit 1 if any check fails

With no drift, checks on the state are checks on the cloud. Each folder must show the account, subscription or project
in its environment's OU, management group or folder; its guardrails attached; a deploy identity that trusts only the
team repo's environment; a budget; and the seven mandatory tags matching the request.
"""
import json
import pathlib
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parents[2]
REQUESTS = [ROOT / "requests/teams"]
GITHUB_OWNER = "reef"
MANDATORY_TAGS = ["app-code", "environment", "owner", "company", "cost-centre", "data-classification", "criticality"]
AWS_OU = {"prod": "workloads_prod", "test": "workloads_nonprod", "dev": "workloads_nonprod", "sbx": "sandbox"}
GCP_FOLDER = {"prod": "production", "test": "nonproduction", "dev": "development", "sbx": "sandbox"}


def resources(module):
    yield from module.get("resources", [])
    for child in module.get("child_modules", []):
        yield from resources(child)


def of_type(state, rtype, mode="managed"):
    return [r["values"] for r in resources(state.get("values", {}).get("root_module", {})) if r["type"] == rtype and r.get("mode", "managed") == mode]


def azapi(state, prefix, rtype="azapi_resource"):
    return [v for v in of_type(state, rtype) if v.get("type", "").split("@")[0].startswith(prefix)]


def remote_output(state, key):
    """An output of a platform layer this tenant read, whether show -json gives it bare or as {value: ...}."""
    for v in of_type(state, "terraform_remote_state", "data"):
        out = (v.get("outputs") or {}).get(key)
        if out is not None:
            return out.get("value", out) if isinstance(out, dict) and set(out) <= {"value", "type", "sensitive"} else out
    return None


def expected(root):
    """(request, env, decommissioning) for tenants/<app>/<cloud>/<env>/<region>."""
    app, cloud, env = pathlib.PurePosixPath(root).parts[1:4]
    path = next((d / f"{app}.yaml" for d in REQUESTS if (d / f"{app}.yaml").is_file()), REQUESTS[0] / f"{app}.yaml")
    req = yaml.safe_load(path.read_text(encoding="utf-8"))
    return req, cloud, env, env in req.get("decommission", {}).get("environments", [])


def check_tags(tags, req, env):
    spec = req["spec"]
    want = {"app-code": spec["app"], "environment": env, "owner": spec["owner"], "company": spec["company"], "cost-centre": spec["costCentre"],
            "data-classification": spec["dataClass"], "criticality": spec["criticality"]}
    wrong = [k for k in MANDATORY_TAGS if (tags or {}).get(k) != want[k]]
    return not wrong, "all seven match the request" if not wrong else f"missing or wrong: {', '.join(wrong)}"


def check_subjects(subjects, spec, env):
    want = f"repo:{GITHUB_OWNER}/{spec.get('repo', spec['app'])}:environment:{env}"
    ok = bool(subjects) and all(s == want for s in subjects)
    return ok, f"only {want}" if ok else f"trusts {sorted(set(subjects)) or 'nothing'}, want only {want}"


def verify_aws(state, req, env, decom):
    spec, checks = req["spec"], {}
    accounts = of_type(state, "aws_organizations_account")
    ou_ids = remote_output(state, "ou_ids") or {}
    if accounts:
        key = "suspended" if decom else AWS_OU[env]
        checks["Account in its OU"] = (accounts[0].get("parent_id") == ou_ids.get(key), f"want {key}")
        checks["Mandatory tags"] = check_tags(accounts[0].get("tags"), req, env)
    elif remote_output(state, "execution_role_arn"):
        checks["Account in its OU"] = (True, "checked in the primary region's folder")
    else:
        checks["Account in its OU"] = (False, "no account in state")
    restricted = spec["customerData"] or spec["dataClass"] == "restricted"
    if restricted:
        scp = (remote_output(state, "policy_ids") or {}).get("lz-scp-data-residency")
        attached = {a.get("policy_id") for a in of_type(state, "aws_organizations_policy_attachment")}
        checks["Guardrails attached"] = (scp is not None and scp in attached, "GR-08 data residency SCP")
    if not decom:
        subjects = []
        for role in of_type(state, "aws_iam_role"):
            if role.get("name", "").endswith("-deploy"):
                for st in json.loads(role.get("assume_role_policy") or "{}").get("Statement", []):
                    for cond in st.get("Condition", {}).values():
                        sub = cond.get("token.actions.githubusercontent.com:sub")
                        subjects += sub if isinstance(sub, list) else [sub] if sub else []
        checks["Deploy identity trusts only the team repo"] = check_subjects(subjects, spec, env)
    budgets = of_type(state, "aws_budgets_budget")
    checks["Budget"] = (any(float(b.get("limit_amount") or 0) > 0 for b in budgets), f"{len(budgets)} budget(s)")
    return checks


def verify_azure(state, req, env, decom):
    spec, checks = req["spec"], {}
    links = azapi(state, "Microsoft.Management/managementGroups/subscriptions", "azapi_resource_action")
    groups = {l.get("resource_id", "").split("/managementGroups/", 1)[-1].split("/", 1)[0] for l in links}
    want = {"reef-decommissioned"} if decom else {"reef-corp", "reef-online"}
    checks["Subscription in its management group"] = (bool(groups) and groups <= want, f"in {sorted(groups) or 'none'}, want one of {sorted(want)}")
    tag_updates = azapi(state, "Microsoft.Resources/tags", "azapi_update_resource")
    tags = (tag_updates[0].get("body") or {}).get("properties", {}).get("tags") if tag_updates else None
    checks["Mandatory tags"] = check_tags(tags, req, env)
    if not decom:
        subjects = [(c.get("body") or {}).get("properties", {}).get("subject") for c in azapi(state, "Microsoft.ManagedIdentity/userAssignedIdentities/federatedIdentityCredentials")]
        checks["Deploy identity trusts only the team repo"] = check_subjects([s for s in subjects if s], spec, env)
    budgets = azapi(state, "Microsoft.Consumption/budgets")
    checks["Budget"] = (any((b.get("body") or {}).get("properties", {}).get("amount", 0) > 0 for b in budgets), f"{len(budgets)} budget(s)")
    return checks


def verify_gcp(state, req, env, decom):
    spec, checks = req["spec"], {}
    projects = of_type(state, "google_project")
    folders = remote_output(state, "folders") or {}
    if projects:
        key = "decommissioned" if decom else GCP_FOLDER[env]
        have = str(projects[0].get("folder_id", ""))
        checks["Project in its folder"] = (bool(folders.get(key)) and have.removeprefix("folders/") == str(folders[key]).removeprefix("folders/"), f"want {key}")
        checks["Mandatory tags"] = check_tags(projects[0].get("labels"), req, env)
    else:
        checks["Project in its folder"] = (False, "no project in state")
    if not decom:
        members = [m.get("member", "") for m in of_type(state, "google_service_account_iam_member") if m.get("role") == "roles/iam.workloadIdentityUser"]
        checks["Deploy identity trusts only the team repo"] = check_subjects([m.split("/subject/", 1)[-1] for m in members], spec, env)
    budgets = of_type(state, "google_billing_budget")
    checks["Budget"] = (bool(budgets), f"{len(budgets)} budget(s)")
    return checks


def verify(root, state):
    req, cloud, env, decom = expected(root)
    return {"aws": verify_aws, "azure": verify_azure, "gcp": verify_gcp}[cloud](state, req, env, decom)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    root, state_file = sys.argv[1], sys.argv[2]
    checks = verify(root, json.loads(pathlib.Path(state_file).read_text()))
    print(f"### Verify `{root}`\n\n| Check | Result | Detail |\n| --- | --- | --- |")
    for name, (ok, detail) in checks.items():
        print(f"| {name} | {'pass' if ok else 'FAIL'} | {detail} |")
    return 0 if all(ok for ok, _ in checks.values()) else 1


if __name__ == "__main__":
    sys.exit(main())
