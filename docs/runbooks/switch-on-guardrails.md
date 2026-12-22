# Switch on the guardrails

| | |
| --- | --- |
| Use when | The owner says to switch on a hook, workflow, ruleset or scan |
| Who | The platform team, one piece per issue and pull request |
| Why they're off | So the first build isn't slowed down ([delivery spec](../spec/delivery.md#ai-sdlc-guardrails)) |

## Steps

Switch each piece on in this order, and fix what it finds before the next.

| Order | Guardrail | How to switch on |
| --- | --- | --- |
| 1 | Git hooks | `lefthook install` on each engineer's laptop (and in agent sandboxes) |
| 2 | Agent hooks | Merge the `hooks` block from `.claude/settings.hooks.disabled.json` into `.claude/settings.json` |
| 3 | Repo security settings | Run `scripts/github/apply-security-settings.sh` (secret scanning, push protection, Dependabot alerts, private vulnerability reporting, read-only Actions token) |
| 4 | Workflows | Rename `.github/workflows/*.yml.disabled` to `.yml`, one workflow per pull request, checks first (`terraform`, `policy`, `security`, `codeql`, `workflows`), then `vend`, `infracost`, `sbom`, `detections` (its live job needs a test workspace), `plan` and `apply` once the repository variables below are set, and `retire` last |
| 5 | Dependabot or Renovate (one, not both) | Rename `.github/dependabot.yml.disabled` to `dependabot.yml`, or install the Renovate app and rename `.github/renovate.json5.disabled` to `renovate.json5` |
| 6 | Ruleset on main | Run `scripts/github/apply-ruleset.sh`, then add each workflow's job as a required check |
| 7 | Environments | Run `scripts/github/apply-environments.sh` (`prod`, `azure-prod` and `gcp-prod` with a required reviewer; the cloud identities trust these names) |

From step 6 on, a person approves every merge.

On this public repo, the checks in step 4 are on, with `vend` and `sbom`. The rest of step 4 waits for cloud accounts. Steps 3 and 6 are on in a form that suits its single maintainer: `DEPENDABOT=0 apply-security-settings.sh` and `SOLO=1 apply-ruleset.sh`. Changes to `main` need a pull request but no second approver, and Dependabot stays off. A bank runs both scripts without those options.

## Verify

A deliberately insecure change gets blocked on its pull request. `tests/policies/insecure/` holds the sample change to try.

## Rollback

Rename the workflow back to `.disabled`, or remove the rule or setting, in a pull request.

## Repository variables and secrets for plan and apply

All cloud access is OIDC; the only stored secrets are the vending GitHub App key, the ServiceNow change token and the Infracost API key.

| Name | Kind | Value from |
| --- | --- | --- |
| `AWS_PLAN_ROLE_ARN`, `AWS_DEPLOY_ROLE_ARN` | variable | `platform/aws/00-bootstrap` outputs |
| `AZURE_TENANT_ID`, `AZURE_PLAN_CLIENT_ID`, `AZURE_DEPLOY_CLIENT_ID` | variable | `platform/azure/00-bootstrap` outputs |
| `GCP_WORKLOAD_IDENTITY_PROVIDER`, `GCP_PLAN_SERVICE_ACCOUNT`, `GCP_DEPLOY_SERVICE_ACCOUNT` | variable | `platform/gcp/00-bootstrap` outputs |
| `LZ_AZURE_RUNNER` | variable | Label of your own runners in the `runner_subnet_id` from `platform/azure/50-network/<region>`. Needed before any Azure plan, because state has no public access. Private repos only |
| `LZ_VENDING_APP_ID` / `LZ_VENDING_APP_KEY` | variable / environment secret | The vending GitHub App installed on the group's organisation |
| `SN_INSTANCE`, `SN_STANDARD_TEMPLATE` / `SN_CHANGE_TOKEN` | variable / secret on the `servicenow` environment | ServiceNow: the instance URL, the sys_id of the "Landing zone apply" standard change template, and an OAuth token for the change API only |
| `AZURE_DETECTIONS_CLIENT_ID`, `DETECTIONS_WORKSPACE_ID` | variable on the `detections-test` environment | A Log Analytics Reader identity and the ID of a test workspace with no real data, for the `detections` live job ([detections/README.md](../../detections/README.md)) |
| `INFRACOST_API_KEY` | secret | Infracost |
| `GITLEAKS_LICENSE` | secret | Only once the repo is owned by an organisation |
