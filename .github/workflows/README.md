# Workflows

A workflow is on once its file ends in `.yml`. The ones ending in `.disabled` are built and wait for the owner; see [docs/runbooks/switch-on-guardrails.md](../../docs/runbooks/switch-on-guardrails.md). Every action is pinned to a commit SHA, every job starts with a read-only token, and cloud access is OIDC only.

| Workflow | Runs on | Does |
| --- | --- | --- |
| `terraform` | pull request | fmt, init, validate and `terraform test` with mocked providers in each changed folder; tflint |
| `policy` | pull request | OPA tests (guardrails, placement) and Checkov against sample plans; `tests/policies/insecure/` must fail |
| `security` | pull request, weekly | Trivy config scan (SARIF to code scanning), Gitleaks, Semgrep |
| `codeql` | pull request, weekly | CodeQL for the workflows and Python scripts |
| `workflows` | pull request | actionlint and zizmor on the workflows |
| `vend` | request pull request | Schema check, placement comment, tenant folders match the request |
| `infracost` | pull request | Cost difference as a comment |
| `detections` | detection pull request, weekly | Schema, samples and offline evaluation of the Sentinel rules in `detections/` (`scripts/check-detections.py`), then each query over `datatable()` fixtures in a test workspace |
| `plan` | pull request | Plans every root the change touches in layer order (`scripts/pipeline/roots.py`), OPA guardrails and Checkov on the plan, provenance attested |
| `apply`, `apply-root` | merge to main | Same roots one at a time: plan, a ServiceNow standard change authorised for production roots, approval in the cloud's prod environment, then apply that exact plan. New AWS and Azure tenants get their account first |
| `attestation` | monthly | One open issue listing apps due, overdue, escalated or orphaned for owner attestation (`scripts/check-attestation.py`) |
| `sandbox-expiry` | daily | Opens an issue 14 days before a sandbox expires, and a pull request that decommissions it once expired (`scripts/check-sandboxes.py`) |
| `retire` | daily | Once a decommission's `closeAfter` passes: the closing apply for each folder, the CMDB callback (`scripts/pipeline/cmdb.py`), then a pull request that removes the closed tenant folders (`scripts/retire.py`) |
| `sbom` | merge to main | SPDX SBOM of the repo, attested |

Required checks are listed in `scripts/github/required-checks.json`.
