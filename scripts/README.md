# Scripts

| Script | Does |
| --- | --- |
| `check.sh` | terraform fmt, validate and test in every folder |
| `tflint.sh` | tflint in every folder |
| `policy-test.sh` | OPA tests (guardrails and placement) and Checkov against sample plans |
| `vend.py` | Validate a request, recommend a cloud, generate its tenant folders (`--check` for drift) |
| `aws/delete-default-vpcs.sh` | Vending step: removes default VPCs from a new account |
| `hooks/` | Scripts the git hooks call |
| `github/` | Repo settings, ruleset and labels as scripts (not applied) |

`github/` scripts, run by hand with an admin token:

| Script | Applied during the bootstrap build? |
| --- | --- |
| `configure-repo.sh` (description, website, topics, visibility, features) | Owner runs it; this sandbox can't change repo settings |
| `labels.sh` | Yes |
| `apply-ruleset.sh` + `ruleset-main.json` + `required-checks.json` | No, switched on later |
| `apply-security-settings.sh` + `allowed-actions.json` | No, switched on later |
| `apply-environments.sh` | No, switched on later |
