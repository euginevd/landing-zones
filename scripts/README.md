# Scripts

| Script | Does |
| --- | --- |
| `check.sh` | terraform fmt, validate and test in every folder |
| `affected.py` | The Terraform folders a change affects, for `check.sh --changed`: changed folders, their callers, and folders that read changed policies, templates or mocks |
| `tflint.sh` | tflint in every folder |
| `policy-test.sh` | OPA tests (guardrails and placement) and Checkov against sample plans |
| `vend.py` | Validate a request, recommend a cloud, generate its tenant folders for AWS, Azure or GCP (`--check` for drift) |
| `check-capabilities.py` | Every tooling capability is hooked in per cloud, and every evidence path exists (`policies/tooling/`) |
| `check-attestation.py` | Apps due, overdue, escalated or orphaned for yearly owner attestation (`--cmdb` for retired apps) |
| `check-exceptions.py` | Every exception has an owner, approvers and an expiry date that hasn't passed (`policies/exceptions/`) |
| `check-detections.py` | Sentinel rules in `detections/`: schema, MITRE mapping, owner, and each rule against its fire and quiet samples (`--render`, `--live` for a test workspace) |
| `pipeline/change.py` | ServiceNow standard change for a production apply: raise it from the plan, wait until authorised, close it |
| `pipeline/verify-tenant.py` | After a tenant apply: checks the state (with a drift-free refresh) for OU or folder, guardrails, deploy trust, budget and tags |
| `retire.py` | Environments whose decommission `closeAfter` has passed; `--archive`, after the closing apply, removes their tenant folders and trims the request or moves it to `requests/archive/` |
| `pipeline/cmdb.py` | CMDB callback after a close: tells ServiceNow which environments are gone and retires the app when all are |
| `check-sandboxes.py` | Sandboxes due to expire within 14 days or past their date; `--raise` adds them to the request's decommission block |
| `custody.py` | Chain of custody for incident evidence: `collect` hashes a file or records a snapshot and writes a manifest signed by the cloud's forensics key, `handoff` logs each hand-off and signs again, `verify` checks every signature and re-hashes |
| `pipeline/plan-policy.sh` | Fails a plan that breaks an OPA guardrail; prints warnings |
| `pipeline/roots.py` | Terraform roots a change touches, in apply order, as a workflow matrix |
| `pipeline/backend.sh` | Backend settings for a root: one state file per folder, named after its path |
| `aws/delete-default-vpcs.sh` | Vending step: removes default VPCs from a new account |
| `diagrams/` | Draws the diagrams in `docs/images/`, one Python script per image, and makes the SVGs render on GitHub |
| `hooks/` | Scripts the git hooks call |
| `github/` | Repo settings, ruleset and labels as scripts |

`github/` scripts, run by hand with an admin token:

| Script | Applied during the bootstrap build? |
| --- | --- |
| `configure-repo.sh` (description, topics, visibility, features) | No; the owner runs it |
| `labels.sh` | Yes |
| `apply-ruleset.sh` + `ruleset-main.json` + `required-checks.json` | No; on since 19 December 2026 with `SOLO=1` |
| `apply-security-settings.sh` + `allowed-actions.json` | No; on since 19 December 2026 with `DEPENDABOT=0` |
| `apply-environments.sh` | No; `dev` and `prod` are on since December 2026, the per-cloud ones come with the pipeline |
