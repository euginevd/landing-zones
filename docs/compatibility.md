---
type: reference
owner: platform team
status: current
last-reviewed: 2026-12-19
---

# Compatibility matrix

What release 1.3.0 was built and tested with. Everything is pinned to an exact version; nothing floats. Tests run with mocked providers only (see the README), so this records what the code was validated against, not what has been deployed. Baseline dated 19 December 2026.

## Terraform and providers

| Component | Version | Where it's pinned |
| --- | --- | --- |
| Terraform | 1.17.3 | `.terraform-version`, workflows |
| hashicorp/aws | 6.75.0 | each folder's `versions.tf` |
| hashicorp/azurerm | 5.16.0 | each folder's `versions.tf` |
| hashicorp/azuread | 3.10.0 | each folder's `versions.tf` |
| Azure/azapi | 2.14.0 | each folder's `versions.tf` |
| Azure/alz | 0.22.2 | Azure platform `versions.tf` |
| microsoft/msgraph | 0.6.0 | Azure `versions.tf` |
| hashicorp/google, google-beta | 8.12.0 | each folder's `versions.tf` |
| integrations/github | 6.13.0 | each folder's `versions.tf` |
| hashicorp/random | 3.9.1 | where used |
| hashicorp/time | 0.14.2 | where used |

Lock files aren't committed, because this repo's build environment couldn't reach the Terraform registry to verify their hashes. Generate and commit them when you adopt it (production guide, section 3).

## Vendor modules

| Module | Version |
| --- | --- |
| Azure/avm-ptn-alz/azurerm | 0.24.0 |
| Azure/avm-ptn-alz-sub-vending/azure | 0.4.1 |
| terraform-google-modules/project-factory/google | 18.4.0 |

## Tools

| Tool | Version |
| --- | --- |
| OPA | 1.23.3 |
| Checkov | 3.4.15 |
| TFLint | 0.66.0 |
| actionlint | 1.7.12 |
| Semgrep | 1.190.0 |
| Infracost | 0.10.54 |

## GitHub Actions

Every action is pinned to a full commit SHA, and `scripts/check-trust-boundaries.py` fails the policy tests if one isn't.

| Action | Version |
| --- | --- |
| actions/checkout | v7.0.1 |
| actions/upload-artifact, download-artifact | v7.0.2, v8.0.2 |
| actions/attest-build-provenance, attest-sbom | v4.2.2, v4.1.0 |
| actions/create-github-app-token | v3.5.0 |
| actions/setup-python | v7.1.0 |
| hashicorp/setup-terraform | v4.0.1 |
| aws-actions/configure-aws-credentials | v6.3.3 |
| azure/login | v3.1.0 |
| google-github-actions/auth | v3.1.0 |
| github/codeql-action | v4.39.7 |
| open-policy-agent/setup-opa | v2.4.0 |
| terraform-linters/setup-tflint | v6.3.2 |
| aquasecurity/trivy-action | v0.36.0 |
| gitleaks/gitleaks-action | v3.0.0 |
| zizmorcore/zizmor-action | v0.9.2 |
| anchore/sbom-action | v0.24.4 |
| infracost/actions | v5.0.2 |

## Test evidence

| Check | Kind | Result at 1.3.0 |
| --- | --- | --- |
| `scripts/check.sh` (fmt, init, validate, test) | Static validation and mocked tests | 85 folders pass, mocked providers |
| `scripts/policy-test.sh` | Policy tests on sample plans and repo files, with deliberately bad samples that must fail | OPA, Checkov, control matrix, exceptions, trust boundaries, capabilities, vending and tenant drift all pass |
| `scripts/tflint.sh` | Static lint | clean |
| Deploy to a real cloud | Runtime | Never run. Nothing here proves a cloud honours the configuration, that the layers apply in order, or that a DR tier is met. |

Mocked tests prove the code says the right thing, not that it works. During development run `scripts/check.sh --changed` and `scripts/policy-test.sh`. The `--changed` run (`scripts/affected.py`) checks changed folders, the folders that call them, and the folders that read a changed policy, template, migration or test mock, counting renamed and deleted files on both sides. Run everything before a release.
