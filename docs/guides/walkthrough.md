# Walkthrough

One YAML file per app goes in, and a locked-down cloud home comes out. This guide follows one request, the AML agents app (`amla`), from the form a product owner fills in to the Terraform that builds its AWS account, and points to the file that does each step. Read it with the repo open beside you.

Three rules hold the repo together:

- Tenants call blueprints, blueprints call modules, and nothing calls a tenant.
- Every platform layer and every tenant folder is its own Terraform state, so a mistake stays small.
- Each guardrail is written once (GR-01 to GR-14) and built with each cloud's own controls.

## 1. Folder map

| Folder | What it owns | Start with |
| --- | --- | --- |
| `requests/` | The input. One file per app in `teams/`, the JSON schema in `schemas/`, the OPA placement policy in `placement/`, brownfield migration waves in `migrations/` | [requests/teams/amla.yaml](../../requests/teams/amla.yaml) |
| `scripts/` | The glue. `vend.py` validates, places and generates tenants; `pipeline/` works out what to plan and apply; `check.sh` and `policy-test.sh` run the offline tests; `github/` holds repo settings as scripts | [scripts/vend.py](../../scripts/vend.py) |
| `tenants/` | The output. Generated Terraform, one folder per app, cloud, environment and region. Never edited by hand | [tenants/amla/aws/prod/sydney/main.tf](../../tenants/amla/aws/prod/sydney/main.tf) |
| `blueprints/` | Modules bundled per workload type and cloud: a shared `base` (account-level parts and the common workload pieces) and the `ai-agent`, `data-platform` and `web-app` types on top | [blueprints/README.md](../../blueprints/README.md) |
| `modules/` | Building blocks per cloud (account, subscription and project vending, networks, OIDC identities, AI gateways), plus `shared/` for naming, tags, Entra groups and the team repo | [modules/shared/tags](../../modules/shared/tags/) |
| `platform/` | The landing zone itself: seven layers per cloud, `00-bootstrap` to `60-transitional`, each its own state. `shared/entra` covers identity for all three | [platform/aws/README.md](../../platform/aws/README.md) |
| `policies/` | Rules as code: native guardrails per cloud, OPA and Checkov rules run on every plan, the exceptions register, backup tiers, tool connectors and the control mapping | [policies/README.md](../../policies/README.md) |
| `templates/team-repo/` | Starter files copied into each vended team repo, including a keyless deploy workflow per cloud | [templates/team-repo/TEMPLATE.md](../../templates/team-repo/TEMPLATE.md) |
| `tests/` | Sample plans (secure and insecure), bad requests and shared mocks for the policy tests | [tests/README.md](../../tests/README.md) |
| `docs/` | The why: intent, cloud specs, decision records, standards, runbooks and guides | [docs/intent.md](../intent.md) |
| `.github/` | Workflows (the checks are on, the ones that need a cloud are `.disabled`), plus CODEOWNERS and templates | [.github/workflows/README.md](../../.github/workflows/README.md) |
| `agents/`, `AGENTS.md`, `.claude/` | Rules, skills and prompts for AI coding agents, Claude Code deny rules and hooks | [AGENTS.md](../../AGENTS.md) |

## 2. The request

### The form

In the target design a product owner opens "Request a cloud account" in ServiceNow. They pick only a few things: the app code (four letters, `amla`), the workload type, the environments and a monthly budget for each. Everything else (cost centre, data class, criticality, owner, contacts) is pulled read-only from the app's CMDB record. The app owner approves in ServiceNow, then a ServiceNow flow, signed in as a GitHub App, commits the file to a `request/<ticket>` branch and opens a pull request.

None of the ServiceNow side is built. Today someone writes the file and opens the pull request by hand. [Connecting ServiceNow](servicenow.md) has the design and a table of what's built.

### The file

[requests/teams/amla.yaml](../../requests/teams/amla.yaml) is what lands in the repo. The parts that matter most:

| Field | amla | What it drives |
| --- | --- | --- |
| `kind` | `Modify` | Create, Modify or Decommission |
| `metadata.ticket` | `RITM0012345` | Stamped on the account so it traces back to the ticket |
| `spec.app` | `amla` | Names everything: `amla-prod`, the roles, the `app-code` tag. The file must be called `amla.yaml` |
| `spec.repo` | `aml-agents` | The repo the team already has, which the deploy role trusts. Leave it out and vending makes one called `amla` |
| `spec.company`, `businessCapability` | `bank`, `Financial crime` | The `company` tag, whose identities reach its Restricted data, and reports by company and capability |
| `spec.workloadType` | `ai-agent` | Picks the blueprint |
| `spec.dataClass`, `customerData` | `restricted`, `true` | Keeps it in Australia (placement rule 1, GR-08) |
| `spec.criticality` | `important` | Backup tier, and whether prod gets a second region |
| `spec.environments` | `dev, test, prod` | One tenant folder each |
| `spec.budgetMonthlyAud` | 3100, 3100, 10000 | Budgets with 80% and 100% alerts |
| `spec.network` | `vpc: true, internet: none, onPrem: true` | A private VPC, AWS only so far |
| `placement.cloud` | `aws` | Set by the platform team in review, never by the form |

### The schema

[requests/schemas/request.v1.json](../../requests/schemas/request.v1.json) is the contract between the form and the pipeline. Each field carries `x-source` (requester, cmdb or platform), so the ServiceNow team can build the form straight from it. A file that fails the schema never gets further.

## 3. Validate and place

[scripts/vend.py](../../scripts/vend.py) has three commands. Run them yourself:

```sh
python3 scripts/vend.py validate requests/teams/amla.yaml   # schema, file name, workload type has a blueprint
python3 scripts/vend.py place requests/teams/amla.yaml      # needs opa on your PATH
python3 scripts/vend.py generate requests/teams/amla.yaml   # writes tenants/amla/...
```

`validate` runs the JSON schema, checks the file is named after `spec.app`, and refuses a workload type with no blueprint yet.

`place` sends the request to the OPA policy in [requests/placement/placement.rego](../../requests/placement/placement.rego), which reads its figures from [data.json](../../requests/placement/data.json). The rules run in order:

1. Customer, confidential and restricted data stay in Sydney or Melbourne, recovery copy included.
2. A cloud drops out if a requested service (say `bedrock-agentcore`) isn't in the primary region.
3. Critical workloads need an in-country recovery region in the same cloud.
4. Critical on a material provider needs a risk sign-off and a tested exit plan (CPS 230).
5. A new material arrangement is flagged to risk for an APRA notice.
6. Heavy dependencies pull the workload to that system's cloud.
7. Clouds at the critical-workload limit drop out of preference.
8. Best fit by tech stack (a Microsoft stack leans Azure, a data stack leans GCP).
9. Ties go to the cloud with the most unused committed spend.

Rules 1 to 3 are hard stops or rule a cloud out. Rules 4 and 5 add sign-offs. The rest pick a winner. The result is posted on the pull request as a comment: the recommended cloud and region, what was ruled out and why, and any sign-offs.

## 4. Review and approval

The platform team reads the comment, sets `placement.cloud` and merges. They can pick a different cloud from the recommendation, but `vend.py` then insists on a `placement.overrideReason`, and a cloud the policy ruled out can't come back. The main branch ruleset is on, so every change to `main` goes through a pull request.

## 5. Generate the tenant folders

`generate` renders the whole batch into a temporary folder first, runs `terraform fmt`, and only writes to `tenants/` if every request rendered. One request makes one folder per environment and region:

```
tenants/amla/aws/dev/sydney/
tenants/amla/aws/test/sydney/
tenants/amla/aws/prod/sydney/      # a critical app would also get prod/melbourne
```

Each folder has `versions.tf`, `providers.tf`, `variables.tf`, `main.tf`, `outputs.tf` and a `tests/tenant.tftest.hcl`. Every file starts with "Generated by scripts/vend.py ... Don't edit; change the request instead."

Open [tenants/amla/aws/prod/sydney/main.tf](../../tenants/amla/aws/prod/sydney/main.tf). It's three module calls, `account`, `access` and `workload`, each pointing at the blueprint with `?ref=<commit SHA>`. Request values become plain inputs, and the AUD budget is converted to USD at the fixed `AUD_PER_USD` rate because AWS Budgets only does USD.

`vend.py generate --check` is the drift test: it fails if a tenant folder no longer matches its request, or if a tenant folder has no request. To retire a tenant you decommission it through its request, never by deleting the folder.

### Blueprint pinning

Tenants don't follow `main`. `BLUEPRINT_VERSIONS` near the top of `vend.py` maps each workload type and cloud to a commit SHA, and that SHA goes into every `?ref=`. A SHA is used instead of a tag because tags can move (and this sandbox can't push tags).

So a blueprint change takes two pull requests:

1. Change the blueprint and merge it.
2. Point `BLUEPRINT_VERSIONS` at the new squash-merge SHA, run `generate` for the affected requests, and merge the regenerated tenants.

That's what PRs like #196 and #199 ("Re-pin the AWS ai-agent blueprint") are. It means a blueprint change rolls out team by team, when the tenants are re-pinned, and never by surprise.

## 6. The pipeline

The checks run on every pull request. The workflows that plan and apply are built and wait for cloud accounts (`.yml.disabled`), so nothing here reaches a cloud yet.

| On | Workflow | What it does |
| --- | --- | --- |
| Pull request touching `requests/` | [vend](../../.github/workflows/vend.yml) | `validate`, `place` (posted as a comment) and `generate --check` on the changed requests |
| Every pull request | `terraform`, `policy`, `security`, `codeql`, `workflows` | fmt, validate, `terraform test` with mocked providers, tflint, OPA and Checkov tests, Trivy, Gitleaks, Semgrep, CodeQL, actionlint and zizmor |
| Every pull request | [plan](../../.github/workflows/plan.yml.disabled) | Plans each affected root in layer order, then runs the OPA guardrails ([plan-policy.sh](../../scripts/pipeline/plan-policy.sh)) and Checkov on the plan |
| Merge to `main` | [apply](../../.github/workflows/apply.yml.disabled) and `apply-root` | Same roots one at a time: plan, wait for approval in the cloud's prod environment, apply that exact plan |

[scripts/pipeline/roots.py](../../scripts/pipeline/roots.py) decides what to run. It finds every changed root, plus every root that uses a changed module or blueprint, and sorts them: platform layers in number order, Sydney before other regions, tenants last.

A new AWS or Azure tenant gets two apply runs. The first targets only the account or subscription, because the workload part signs in to an account that doesn't exist yet. The second applies the whole folder.

Cloud access is OIDC only: each cloud's `00-bootstrap` creates plan and deploy identities that trust this repo's workflows. No cloud keys are stored anywhere (GR-09).

## 7. What each cloud builds

The blueprint is split into parts so each part runs with one set of credentials. The account-level parts and the common workload pieces live in [blueprints/base](../../blueprints/base/README.md), shared by every workload type; the type's workload part adds its own pieces.

### AWS (amla)

[blueprints/ai-agent/aws](../../blueprints/ai-agent/aws/README.md):

| Part | Runs in | Builds |
| --- | --- | --- |
| `account` | Management account | Entra read-only group, the account in the Workloads OU (Control Tower enrols it), budget alerts, the GR-08 residency policy for confidential and restricted data. Uses [modules/aws/account-vending](../../modules/aws/account-vending/) |
| `access` | infra-identity | Read-only permission set for the team in IAM Identity Center |
| `workload` | The team's new account | State bucket, OIDC plan and deploy roles trusting only the team repo, KMS key, backup vault, a permissions boundary for roles the team makes, the team repo and its GitHub environment, the AI pieces, and the private VPC |

The AI pieces are AgentCore memory, a tool gateway with a Cedar policy engine (enforcing in prod and `LOG_ONLY` in dev and test), and model logs to Log Archive. The team repo makes its own Bedrock inference profiles, with cost tags the deploy role enforces. The VPC comes from [modules/aws/team-vpc](../../modules/aws/team-vpc/): a /22 from IPAM, no internet or NAT gateway, attached to Cloud WAN.

### Azure

[blueprints/ai-agent/azure](../../blueprints/ai-agent/azure/README.md) has `subscription` (the subscription in Corp or Online, a VNet from IPAM on the Virtual WAN hub, a team deploy identity, Reader for the team, and an Entra Agent ID per agent) and `workload` (state, backup vaults, the team repo, and Foundry Agent Service behind private endpoints). Teams never deploy models; they call the shared AI gateway in `platform/azure/50-network`. No tenant runs here yet; [the test request](../../tests/requests/frda.yaml) proves vending for it.

### GCP

[blueprints/ai-agent/gcp](../../blueprints/ai-agent/gcp/README.md) has `project` (the project in its environment folder, a subnet in the Shared VPC, a deploy service account, Viewer for the team, and VPC Service Controls for confidential and restricted data) and `workload` (state bucket, Backup and DR vault, the team repo, and agents on Agent Runtime calling models through the Apigee gateway). No tenant runs here yet; [the test request](../../tests/requests/doca.yaml) proves vending for it.

### Other workload types

[blueprints/data-platform](../../blueprints/data-platform/README.md) and [blueprints/web-app](../../blueprints/web-app/README.md) use the same base parts and swap in their own workload part. arch-desk is the first on `web-app` ([its request](../../requests/teams/arch.yaml)), with AI, a PostgreSQL database and an approved way out to Microsoft sign-in and GitHub. No tenant uses `data-platform` yet. Each has its own tests in all three clouds.

### What the tenant stands on

Every tenant reads the platform's outputs from remote state. The platform is seven layers per cloud, applied in number order ([decision 0007](../decisions/0007-layers.md)):

```
00 bootstrap → 10 org → 20 identity → 30 logging → 40 security → 50 network → 60 transitional
                                                                                    ↓
                                                                         tenants (read only)
```

`40-security` is where the guardrails are switched on in each cloud, and `50-network` holds the hubs, inspection and AI gateways. Each cloud's README ([AWS](../../platform/aws/README.md), [Azure](../../platform/azure/README.md), [GCP](../../platform/gcp/README.md)) has a layer table and network and identity diagrams.

### What the team ends up with

An account (or subscription or project), read-only console access through single sign-on, a GitHub repo made from [templates/team-repo](../../templates/team-repo/) with a keyless deploy workflow, and a deploy identity that trusts only that repo. From then on the team ships through pull requests in its own repo, not this one.

## 8. Tags and guardrails

### Tags

[modules/shared/tags](../../modules/shared/tags/main.tf) builds one map used as AWS tags, Azure tags and GCP labels. Seven are mandatory: `app-code`, `environment`, `owner`, `company`, `cost-centre`, `data-classification` and `criticality`. The pipeline adds `repo` and `commit`, so anything in the cloud maps back to its code. Values come straight from the request, which is why the form pulls most of them from the CMDB. Full rules are in the [tagging standard](../standards/tagging.md).

### Guardrails

The 14 guardrails are listed once in [docs/standards/guardrails.md](../standards/guardrails.md), with a table of how each is enforced per cloud and where each one stops. Each is enforced at up to three points:

| Where | How | Files |
| --- | --- | --- |
| In the cloud | SCPs and RCPs, Azure Policy, Org Policy and IAM deny. The cloud refuses the call, whoever makes it | [policies/guardrails/](../../policies/guardrails/), applied by each `platform/<cloud>/40-security` |
| On every plan | OPA and Checkov fail the plan before apply | [policies/opa/guardrails/guardrails.rego](../../policies/opa/guardrails/guardrails.rego), [policies/checkov/](../../policies/checkov/) |
| Before the plan | Placement refuses customer data outside Australia, and the GCP project blueprint refuses an API not on the GR-11 list | [placement.rego](../../requests/placement/placement.rego), [blueprints/base/gcp/project](../../blueprints/base/gcp/project/variables.tf) |

Exceptions are files in [policies/exceptions/](../../policies/exceptions/README.md), each with an owner and an expiry. [tests/policies/insecure/](../../tests/policies/insecure/) holds deliberately bad plans that the policy tests must refuse.

## 9. What's switched off

| What | State | Switch on with |
| --- | --- | --- |
| Workflows that plan, apply and retire, plus `infracost`, `attestation` and `sandbox-expiry` | Committed as `.yml.disabled` | [switch-on runbook](../runbooks/switch-on-guardrails.md), once there are cloud accounts to run them against |
| Git hooks (lefthook) and Claude Code hooks | Written, not active. The Claude Code deny rules in `.claude/settings.json` are on | `lefthook install`; merge `.claude/settings.hooks.disabled.json` |
| Dependabot or Renovate | `.disabled` | Same runbook, step 5 |
| GitHub environments with required reviewers | Scripted, not applied | `scripts/github/apply-environments.sh` |
| ServiceNow form, flow and callback | Not built | [Connecting ServiceNow](servicenow.md) |
| App-code format check in the clouds | Built, `enforce_app_code_tag = false` in each `40-security` | Set it to `true` |
| AWS tool gateway policy in dev and test | `LOG_ONLY` (prod enforces) | `gateway_policy_mode = "ENFORCE"` on the tenant |
| Any live cloud | Never deployed; every test runs against mocked providers | [Production guide](production.md) |

Already on: secret scanning, push protection and the main branch ruleset, in a single-maintainer form.

## 10. Reading order

1. [docs/intent.md](../intent.md): what it's for and the rules it keeps.
2. [requests/teams/amla.yaml](../../requests/teams/amla.yaml), then [request.v1.json](../../requests/schemas/request.v1.json).
3. [placement.rego](../../requests/placement/placement.rego) and its [tests](../../requests/placement/placement_test.rego).
4. [scripts/vend.py](../../scripts/vend.py): `main()`, `render()`, then `aws_files()`.
5. [tenants/amla/aws/prod/sydney/](../../tenants/amla/aws/prod/sydney/): what `vend.py` wrote.
6. [blueprints/ai-agent/aws/](../../blueprints/ai-agent/aws/README.md), then the modules it calls.
7. [platform/aws/README.md](../../platform/aws/README.md) and [decision 0007](../decisions/0007-layers.md).
8. [docs/standards/guardrails.md](../standards/guardrails.md) and [policies/](../../policies/README.md).
9. [scripts/pipeline/roots.py](../../scripts/pipeline/roots.py) and the [workflows README](../../.github/workflows/README.md).
10. [docs/spec/delivery.md](../spec/delivery.md) for the full process, and the [decision records](../decisions/README.md) for anything that makes you ask "why".

To see it all run locally:

```sh
scripts/check.sh tenants/amla/aws/prod/sydney   # fmt, validate and the tenant's mocked test
scripts/policy-test.sh                          # guardrails, placement, vending and tenant drift
```
