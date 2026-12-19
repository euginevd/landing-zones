#!/usr/bin/env python3
"""Static checks on the pipeline's trust boundaries (docs/standards/trust-boundaries.md), run by policy-test.sh.

Covers the workflows in .github/workflows (enabled or .disabled) and the team repo deploy templates."""
import pathlib
import re
import sys

import yaml

ROOT = pathlib.Path(__file__).resolve().parent.parent
errors = []


def load(path):
    return yaml.load(path.read_text(), Loader=yaml.BaseLoader)


workflows = sorted((ROOT / ".github/workflows").glob("*.yml*"))
templates = sorted((ROOT / "templates/team-repo/clouds").glob("*/.github/workflows/deploy.yml"))
samples = [pathlib.Path(a).resolve() for a in sys.argv[1:]]  # extra files, e.g. the bad samples in tests/policies/workflows
for path in workflows + templates + samples:
    name = path.relative_to(ROOT).as_posix() if path.is_relative_to(ROOT) else path.name
    text, wf = path.read_text(), load(path)
    triggers = wf.get("on", {}) if isinstance(wf.get("on"), dict) else {}
    if "pull_request_target" in triggers or "workflow_run" in triggers:
        errors.append(f"{name}: pull_request_target and workflow_run run untrusted code with secrets")
    if "permissions" not in wf:
        errors.append(f"{name}: no top-level permissions; the default token is too broad")
    elif isinstance(wf["permissions"], str) and wf["permissions"] in ("write-all",):
        errors.append(f"{name}: write-all permissions")
    for ref in re.findall(r"uses:\s*([^\s#]+)", text):
        if ref.startswith("./") or ref.startswith("docker://"):
            continue
        if not re.search(r"@[0-9a-f]{40}$", ref):
            errors.append(f"{name}: {ref} isn't pinned to a commit SHA")
    if "persist-credentials: false" not in text and "actions/checkout" in text:
        errors.append(f"{name}: checkout keeps the token in .git; set persist-credentials: false")
    for job_name, job in (wf.get("jobs") or {}).items():
        perms = job.get("permissions") or wf.get("permissions") or {}
        uses_cloud = any(k in str(job) for k in ("configure-aws-credentials", "azure/login", "google-github-actions/auth"))
        if isinstance(perms, dict) and perms.get("id-token") == "write" and job.get("if", "").find("pull_request") >= 0 and "environment" in job and "deploy" in job_name:
            errors.append(f"{name}/{job_name}: a deploy job runs on pull requests")
        for step in job.get("steps") or []:
            if "${{" in str(step.get("run", "")):
                errors.append(f"{name}/{job_name}: a run script expands ${{{{ }}}} directly; pass it through env so it can't inject shell")
        if uses_cloud and "environment" in job and "concurrency" not in wf and "concurrency" not in job and "workflow_call" not in triggers:
            errors.append(f"{name}/{job_name}: deploys without a concurrency group, so two runs can race on the same state")
        if uses_cloud and "environment" not in job:
            errors.append(f"{name}/{job_name}: signs in to a cloud without a GitHub environment, so OIDC subjects can't tell it apart")

apply_root = ROOT / ".github/workflows/apply-root.yml.disabled"
text = apply_root.read_text()
if "gh attestation verify" not in text or "-out=tfplan" not in text or "apply -lock-timeout=10m tfplan" not in text:
    errors.append("apply-root: the apply must use the saved plan, verified by its attestation")
if "concurrency" not in load(ROOT / ".github/workflows/apply.yml.disabled"):
    errors.append("apply: needs a concurrency group; apply-root runs inside it")
if "-lockfile=readonly" not in text:
    errors.append("apply-root: init must refuse to change the lock file at apply")

for t in templates:
    wf = load(t)
    deploy = wf["jobs"].get("deploy", {})
    if deploy.get("needs") != "evals":
        errors.append(f"{t.relative_to(ROOT)}: deploy must need the evals job")
    if "push" not in deploy.get("if", ""):
        errors.append(f"{t.relative_to(ROOT)}: deploy must run only on push to main")

print(*errors, sep="\n", file=sys.stderr) if errors else print(f"trust boundaries hold in {len(workflows)} workflows and {len(templates)} team repo templates")
sys.exit(1 if errors else 0)
