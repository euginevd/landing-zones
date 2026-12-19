# landing-zones

> **Disclaimer:** a repo like this is typically private; it's shown here as public for sharing purposes, with fictional names, policies and data. Nothing here describes a real bank, and nothing in it has been applied to a real cloud.

Terraform monorepo for secure-by-default landing zones across AWS, Azure and GCP, for a fictional Australian bank running in Sydney, Melbourne and Singapore. Teams ask for what they need through a request file (or ServiceNow), and vending gives them an account, subscription or GCP project, their own repo, a deploy identity that trusts only that repo, and read-only console access. Nothing gets built by hand.

Start with [docs/intent.md](docs/intent.md). The decisions behind it are in [docs/decisions/](docs/decisions/index.md), and each cloud's spec is in [docs/spec/](docs/spec/).

## Layout

| Folder | What it holds |
| --- | --- |
| `docs/` | Intent, specs, decision records, standards, policies, runbooks |
| `agents/` | Shared skills and prompts for coding agents |
| `.github/` | Workflows (committed as `.disabled`), CODEOWNERS, templates |
| `requests/` | Team request files, their JSON schema and the placement policy |
| `modules/` | Small building blocks per cloud |
| `blueprints/` | Bundles of modules for common workloads |
| `templates/` | Starter files for each vended team repo |
| `platform/` | Shared layers per cloud, numbered 00 to 60, plus `shared/` for cross-cloud hooks |
| `tenants/` | One folder per team, app, cloud, environment and region, generated from requests |
| `policies/` | Guardrails, tagging, backup, OPA and Checkov rules, control mapping, exceptions |
| `scripts/` | Setup and helper scripts |
| `tests/` | Shared mocks, sample plans and policy tests |

Every leaf folder is one Terraform state. Platform layers apply in number order, tenants call blueprints, blueprints call modules, and nothing calls a tenant.

## Test it

The repo is code only. Every layer, module and tenant validates and passes `terraform test` against mocked providers, so you need no cloud account.

```sh
scripts/check.sh              # fmt, validate and test every folder
scripts/check.sh platform/aws # or just one tree
scripts/policy-test.sh        # OPA and Checkov policy tests
```

You need Terraform 1.17.3 (see `.terraform-version`). Providers are pinned to exact versions in each folder's `versions.tf`.

## Bootstrap and deploy, in brief

1. Run each cloud's `platform/<cloud>/00-bootstrap` once by hand with an admin credential. It creates the state store and two pipeline identities (plan and deploy) trusted through GitHub OIDC.
2. Fill in the backend config for each folder (`backend.hcl`, not committed) and rename the workflows in `.github/workflows/` from `.disabled` to `.yml`.
3. The pipeline then plans on every pull request and applies layers in number order on merge: 10-org, 20-identity, 30-logging, 40-security, 50-network, 60-transitional.
4. Teams are vended by adding a request file under `requests/teams/`.

Guardrails (hooks, workflows, rulesets, scans) are built but switched off. See [docs/runbooks/switch-on-guardrails.md](docs/runbooks/switch-on-guardrails.md).

## Licence

[MIT](LICENSE)
