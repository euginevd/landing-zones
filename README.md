<div align="center">

# Enterprise Multi-Cloud Landing Zones

Reef Financial Group · Shared cloud platform

**Secure by design. Automated by default.**

Secure cloud foundations for AWS, Azure and Google Cloud, built in Terraform for a fictional Australian financial group. One set of rules covers all three clouds, and a team gets its cloud environment from one request file.

[![Terraform](https://img.shields.io/badge/Terraform-1.17.3-844FBA?logo=terraform&logoColor=white)](.terraform-version)
[![AWS provider](https://img.shields.io/badge/aws-6.75.0-232F3E?logo=amazonwebservices&logoColor=white)](docs/compatibility.md)
[![azurerm](https://img.shields.io/badge/azurerm-5.16.0-0078D4?logo=microsoftazure&logoColor=white)](docs/compatibility.md)
[![google](https://img.shields.io/badge/google-8.12.0-4285F4?logo=googlecloud&logoColor=white)](docs/compatibility.md)<br>
[![Offline tests](https://img.shields.io/badge/offline%20tests-102%20folders%2C%20378%20runs-2EA44F)](#status-and-evidence)
[![Runs locally](https://img.shields.io/badge/runs%20locally-no%20cloud%20account%20needed-0B6B74)](#run-it-locally)

<a href="https://github.com/euginevd/reef-architecture"><img src="docs/images/icon-reef.svg" alt="Reef Financial Group" width="18" align="absmiddle"> reef-architecture</a> &nbsp;&nbsp; <a href="https://github.com/euginevd/aml-agents"><img src="docs/images/icon-bank.svg" alt="Reef Bank" width="18" align="absmiddle"> aml-agents</a> &nbsp;&nbsp; <a href="https://github.com/euginevd/arch-desk"><img src="docs/images/icon-reef.svg" alt="Reef Financial Group" width="18" align="absmiddle"> arch-desk</a> &nbsp;&nbsp; <a href="https://github.com/euginevd/travel-claims"><img src="docs/images/icon-umbrella.svg" alt="UnderCover" width="18" align="absmiddle"> travel-claims</a>

[Architecture](#architecture) · [See it work](#see-it-work) · [Security](#security-by-design) · [Operating model](#operating-model) · [Run it locally](#run-it-locally) · [Status](#status-and-evidence)

</div>

## The problem

A bank in three clouds needs the same answers in each: where data may live, who can change what, how logs are kept, how traffic is inspected and how a new team gets started. Kept in wiki pages and tickets, those answers drift apart from one cloud to the next.

This repository writes them once, in [one intent](docs/intent.md), a [spec for each cloud](docs/spec/) and a set of [decision records](docs/decisions/README.md), then builds them with each cloud's own controls.

## Architecture

<p align="center">
  <img src="docs/images/overview.svg" alt="Platform overview: governed delivery, landing zones in three clouds and shared security controls" width="100%">
</p>

Each cloud gets its own native landing zone, in the same seven layers. Team environments sit outside the layers and only read what the platform publishes. [More diagrams](docs/architecture.md) run from the enterprise view to bringing in existing estates.

<details>
<summary><b>The seven layers</b> and what each one builds</summary>

Applied in number order, each in its own Terraform state. A layer reads the outputs of the layers before it and never writes to them ([decision 0007](docs/decisions/0007-layers.md)). Each cloud's README has its own list: [AWS](platform/aws/README.md), [Azure](platform/azure/README.md), [Google Cloud](platform/gcp/README.md).

| Layer | What it builds |
| --- | --- |
| `00-bootstrap` | State storage, pipeline identities and OIDC trust. Run once by hand |
| `10-org` | OUs, management groups or folders, and the platform accounts |
| `20-identity` | Entra ID federation, access groups and permission sets |
| `30-logging` | Central logs and the security data lake, in Sydney and Melbourne |
| `40-security` | Guardrails, security services and backup |
| `50-network` | IP plan, core network, inspection, ingress and hybrid links, per region |
| `60-transitional` | Intake for existing accounts, subscriptions and projects, in audit mode |

</details>

<details>
<summary><b>The seven principles</b> and whether the code enforces each one</summary>

The full set is in the [architecture vision](docs/intent.md).

| Principle | What it means here | Status |
| --- | --- | --- |
| One intent, native controls | Each requirement is written once and enforced with the cloud's own control: SCPs and RCPs, Azure Policy, Organization Policy and IAM deny | Enforced in code, tested offline |
| Secure by default | Guardrails are deployed before the first account, subscription or project is vended. Exceptions are files in Git, with an owner and an expiry | Guardrails and the exception checks are in code and tested offline; the rollout order needs live validation |
| Keyless cloud delivery | Platform and team pipelines sign in to each cloud through OIDC federation, with no stored cloud keys. GR-09 is written to block new IAM user access keys, Entra client secrets and Google service account keys. Credentials for other systems, such as the vending GitHub App key and the ServiceNow token, are still held as secrets | Enforced in code (OIDC trust, GR-09), tested offline |
| Everything through a pull request | Platform, policy and team changes are reviewed in Git. The pipeline is the only writer to production (GR-05, with the gaps listed in the guardrail catalogue) | Operating principle: the checks are on, and the plan and apply workflows are built but switched off |
| Small blast radius | Every leaf folder is its own state. Tenants pin blueprints to a commit, so changes roll out team by team | Enforced by repo structure and vending |
| Brownfield is a first-class path | Existing estates land in a Transitional area in audit mode, and must satisfy the required guardrails before transition | Enforced in code (`60-transitional` tests), needs live validation on a real estate |
| Australian data stays in Australia | Customer data is placed only in Sydney and Melbourne, and Singapore is kept free of Australian customer data (GR-01, GR-08) | Enforced in code for resource placement; data flows need live validation (see GR-08's gaps) |

</details>

## See it work

A team writes one request file. This is the one for the AML agents app (`amla`), cut down from [`requests/teams/amla.yaml`](requests/teams/amla.yaml):

```yaml
spec:
  app: amla
  workloadType: ai-agent
  dataClass: restricted
  customerData: true
  criticality: important
  regions: { primary: sydney }
  environments: [dev, test, prod]
  aiServices: [bedrock-agentcore, claude]
  network: { vpc: true, internet: none, onPrem: true }
```

`python3 scripts/vend.py place requests/teams/amla.yaml` runs the [placement policy](requests/placement/placement.rego) and says where it lands, and why. This is what it posts on the pull request:

> **Placement: aws, sydney**
>
> Decided by Rule 8: best fit for the workload.
>
> | Ruled out | Why |
> | --- | --- |
> | azure | Rule 2: bedrock-agentcore not in sydney |
> | gcp | Rule 2: bedrock-agentcore not in sydney |

Once the platform team confirms the cloud, `vend.py generate` writes one Terraform folder per environment, each calling the `base` and `ai-agent` blueprints pinned to a commit.

<details>
<summary><b>What vending writes:</b> the tenant folders and the generated Terraform</summary>

```text
tenants/amla/aws/dev/sydney/
tenants/amla/aws/test/sydney/
tenants/amla/aws/prod/sydney/
```

From the prod folder's `main.tf`, cut down:

```hcl
# Generated by scripts/vend.py from requests/teams/amla.yaml. Don't edit; change the request instead.
module "account" {
  source        = "git::https://github.com/euginevd/landing-zones.git//blueprints/base/aws/account?ref=8212e86..."
  app           = "amla"
  environment   = "prod"
  data_class    = "restricted"
  criticality   = "important"
  customer_data = true
  ticket        = "RITM0012345"
}

module "workload" {
  source = "git::https://github.com/euginevd/landing-zones.git//blueprints/ai-agent/aws/workload?ref=8212e86..."
}
```

</details>

From there the pipeline plans each folder, raises a change record for production and applies through the team's own keyless identity (built, switched off today). The [walkthrough](docs/guides/walkthrough.md) follows this request end to end, and the [AML agents app](https://github.com/euginevd/aml-agents) shows what the team builds in the accounts it gets.

## Security by design

### Guardrails

Fourteen guardrails, `GR-01` to `GR-14`, are written once in [docs/standards/guardrails.md](docs/standards/guardrails.md), which also shows where each one stops: what the cloud refuses, what only the pipeline catches, and what is detective only.

| Domain | Enforced from the start | Audit first, then enforced |
| --- | --- | --- |
| Data residency | GR-01 approved regions, GR-08 customer data stays in Australia | GR-12 trusted identities and networks |
| Change control | GR-05 only the pipeline writes, GR-09 no long-lived keys | GR-11 approved services only |
| Data protection | GR-03 no public storage, GR-04 group-owned keys | GR-10 encryption in transit, GR-14 backups by tier |
| Visibility | GR-06 logs can't be turned off, GR-07 required tags | |
| AI governance | GR-13 approved AI models only | |
| Network | GR-02 no direct internet | |

The intended deployment sequence puts all fourteen in place in `40-security`, before the first team is vended. The audit ones report across the group and are enforced on a canary until their findings are clean; new guardrails follow the same path, and each enforcement mechanism has its own rollback. The [control matrix](docs/standards/control-matrix.md) maps every guardrail to APRA CPS 234 and CPS 230, the ISM, ASD Essentials, ASD's AI guidance, CIS and the Privacy Act, as a starting point for a bank's own assessment, not as evidence of compliance.

<details>
<summary><b>Threats and controls:</b> what could go wrong, what stops it and the test that checks it</summary>

Each threat has a control outside the team's reach, and each control has a test. The [trust boundaries](docs/standards/trust-boundaries.md) page has the full list and the risk left over.

| Threat | Control | Tested by |
| --- | --- | --- |
| A team deploys public storage or into an unapproved region | GR-01 and GR-03 as SCPs, Azure Policy and Organization Policy, plus OPA and Checkov on every plan | Insecure sample plans in [`tests/policies/insecure`](tests/policies/insecure), refused in all three clouds |
| A pull request deploys before review | Deploy identities trust only `main` or a GitHub environment, never `pull_request` or wildcards | `modules/aws/github-oidc-roles`, `modules/gcp/github-wif` and Azure subscription vending tests |
| A deploy identity widens its own access | An SCP stops anyone but the platform role, vending and break-glass changing pipeline roles or OIDC trust | `deploy_roles_cannot_change_their_own_trust` in AWS `40-security` |
| A workflow input injects shell, or untrusted code gets secrets | Inputs reach scripts only through `env`; no `pull_request_target` or `workflow_run` | [`scripts/check-trust-boundaries.py`](scripts/check-trust-boundaries.py) and its bad samples |
| One team reaches another team's cloud or state | Each deploy identity writes only its own account, subscription or project, and its own state | Blueprint and tenant tests |
| An agent calls a model outside the approved list | GR-13 in each cloud, and the AI gateway exposes only approved models | `40-security` tests in all three clouds, and the GCP gateway tests |
| An exposed brownfield account joins the main estate | It stays in Transitional, in audit mode, until it passes the guardrails | `unready_account_cannot_move` and `exposed_or_overlapping_account_cannot_move` in each `60-transitional` |

</details>

### Identity and network

People sign in through Entra ID with phishing-resistant MFA, such as passkeys, and admin access is just in time through Entra PIM, time-boxed and approved. Pipelines deploy through GitHub OIDC with no stored cloud keys, every AI agent gets its own identity, and break-glass accounts raise an alert when used. Traffic is private by default: hub and spoke in Sydney and Melbourne, inspection in every cloud, private endpoints, and DNS filtering on every network. The [identity](docs/spec/identity.md) and [network](docs/spec/network.md) specs have the detail.

<details>
<summary><b>Identity picture:</b> people, pipelines, AI agents and break-glass</summary>

<p align="center">
  <img src="docs/images/identity.svg" alt="Identity and access for people, pipelines, AI agents and break-glass across three clouds" width="100%">
</p>

</details>

<details>
<summary><b>Network picture:</b> hubs in Sydney and Melbourne</summary>

<p align="center">
  <img src="docs/images/network.svg" alt="Private network design across three clouds, with hubs in Sydney and Melbourne" width="100%">
</p>

</details>

### AI agent security

The `ai-agent` blueprint gives a team that runs agents a controlled place to run them: an identity per agent, approved models only, private paths, token limits, logs and a kill switch. It can't decide what an agent should be allowed to do, or which decisions need a person. That stays with the app owner, and the [AI agent standard](docs/standards/ai-agents.md) sets out the split.

<details>
<summary><b>Who does what:</b> the platform and the app owner</summary>

| Area | Platform provides | App owner is responsible for |
| --- | --- | --- |
| Identity | A deploy identity and one identity per agent, never shared, never with keys | Giving each agent only the permissions its task needs |
| Models and tools | The approved model list (GR-13) and a gateway that exposes only registered tools | Choosing approved models and tools, and registering its MCP servers |
| Network paths | Model and tool calls through private endpoints and gateways only | Not adding other egress paths |
| Limits | Per-team token limits and budgets | Per-agent step, time and tool-call limits |
| Telemetry | Model, gateway and identity logs to the locked archive and SIEM | Logging each agent decision and tool call with a trace ID |
| Emergency stop | A per-team kill switch ([runbook](docs/runbooks/ai-kill-switch.md)) | A way to drain its own agents, and a business fallback |
| Pre-deploy evaluation | A deploy workflow that won't run unless the evals pass | Writing and maintaining the evals |
| Human approval | Nothing: the platform can't know which decisions need a person | Deciding which actions need a person, and recording that approval |

Content filtering is configured in each cloud as a backstop, not a substitute for the app's own checks: a central Bedrock guardrail that every AWS account can apply (the app must attach it to its calls), an Azure AI Content Safety policy on every gateway model deployment, and a Model Armor template on the Google Cloud gateway with an organisation-wide floor setting for Vertex AI. That's the configured design, checked by the offline tests; that it filters every call at runtime hasn't been verified in a live cloud.

</details>

### Logging and detection

Every cloud collects its logs centrally, keeps them locked, raises findings with its own security services, and sends both to Microsoft Sentinel. Detection rules are code with tests, evidence is signed and kept immutable, and every incident's lessons become new detections.

<details>
<summary><b>Logging picture:</b> from each cloud to Microsoft Sentinel</summary>

<p align="center">
  <img src="docs/images/logging.svg" alt="Logging and detection flow from each cloud to Microsoft Sentinel" width="100%">
</p>

</details>

## Workload vending

<p align="center">
  <img src="docs/images/vending.svg" alt="Workload vending from ServiceNow request, through GitHub, to the chosen cloud" width="100%">
</p>

> **Status:** the ServiceNow steps (the request form, approval, the GitHub integration that raises the pull request, and the ticket callback and close) are designed, not built: see the [ServiceNow guide](docs/guides/servicenow.md). Today a request is a pull request raised by hand. Steps 4 and 5 are built and tested offline; steps 6 and 7 are built in workflows that are switched off.

<details>
<summary><b>The eight steps,</b> from request to handover</summary>

1. **Submit.** A team asks for a new cloud environment in ServiceNow. The app code pulls the owner, cost centre, data class and criticality from the CMDB.
2. **Approve.** The app owner approves in ServiceNow, with security and risk added when the data class or criticality needs it. A rejected request never reaches GitHub.
3. **Pull request.** ServiceNow's GitHub integration, a GitHub App on this repo only, adds the request file under [`requests/teams/`](requests/teams/) on its own branch and links the PR to the ticket. Engineers and migration waves raise the same file directly, through the same gates.
4. **Validate and place.** The JSON schema checks the request, the [placement policy](requests/placement/placement.rego) (OPA) recommends a cloud and names any sign-offs, and the plan is checked by OPA guardrails, Checkov and a cost estimate.
5. **Review and merge.** The platform team confirms the cloud, and [`scripts/vend.py`](scripts/vend.py) writes the tenant folders, each calling a blueprint pinned to a commit.
6. **Provision.** The apply workflow plans each tenant folder, raises a ServiceNow change record for production and waits until it's authorised, waits for production approval, then applies that exact plan through the cloud's OIDC deploy identity.
7. **Verify and hand over.** After each tenant apply, the workflow checks for drift, then placement, data residency, deploy trust, budget and tags. The result then goes back to the ticket.
8. **Close.** The ticket records the cloud ID, team repo and access group, and closes only after deployment and verification succeed.

</details>

<details>
<summary><b>Workload foundations:</b> what one request gives a team in each cloud</summary>

| Capability | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Workload isolation | Account in the Workloads OU, enrolled in Control Tower | Subscription in Corp or Online | Project in its environment folder |
| Network | On request: a private VPC from IPAM, attached to the Cloud WAN hub, with no internet access except destinations approved by name | VNet from the IPAM pool on the Virtual WAN hub | Subnet in the environment's Shared VPC |
| Deploy identity | Role trusting only the team repo | Managed identity, federated to the team repo | Service account, federated to the team repo |
| Human access | Read-only through Identity Center | Reader through Entra | Viewer through Cloud Identity |
| AI foundations (optional: the `ai-agent` blueprint, or a switch on an AWS web app) | AgentCore with Bedrock in Australia; Claude through Bedrock alone for a web app | Foundry Agent Service through the private AI gateway | Agent Runtime through the private Apigee gateway |
| Backup and DR | Backup policies and a second region by tier | By tier | By tier |
| Team repo | Created from [`templates/team-repo`](templates/team-repo) with a keyless deploy workflow | Same | Same |

</details>

## Operating model

Every change is a reviewed pull request, and only the pipeline is meant to change a cloud. The platform team owns the layers, security engineering approves the policies, and each workload has a named owner. Exceptions are files in Git with an owner and an end date.

<details>
<summary><b>How each part works:</b> ownership, onboarding, change, exceptions and running it</summary>

| Area | How it works |
| --- | --- |
| Ownership | [CODEOWNERS](.github/CODEOWNERS) sets who approves what: the platform team owns layers, modules, blueprints and vending; security engineering approves policies, guardrails and the pipeline; the platform owner approves the intent, AGENTS.md and decision records ([decision 0027](docs/decisions/0027-ownership.md)). Every workload has an app owner and app code from the CMDB |
| Workload onboarding | One request file per app, from ServiceNow or a pull request, validated, placed and vended as above. Teams then deploy from their own repo through their own keyless identity |
| Change management | Every change goes through a reviewed pull request. Each production apply is designed to raise a ServiceNow change record that must be authorised first ([decision 0025](docs/decisions/0025-change-records.md); built, switched off). Tenants pin blueprints by commit, so a change rolls out team by team |
| Exceptions | A file in Git per exception: one control, one scope, an owner, platform and security approval, and an expiry within 12 months ([register](policies/exceptions/README.md)) |
| Run | [Runbooks](docs/runbooks/README.md) for first deploy, DR tests, incident response and the AI kill switch. App owners confirm each account, subscription or project once a year ([attestation](docs/standards/attestation.md)), and access is reviewed each quarter |

</details>

### Resilience

Each workload gets a recovery tier with group-defined targets. Critical and important tiers rest on replication to Melbourne, every tier keeps locked backups, and failover routes traffic to healthy recovery capacity. The AML and travel claims apps are the exception: they run in Sydney only, as an accepted risk, because Melbourne doesn't have every AWS service they need ([decision 0071](docs/decisions/0071-important-tier.md)). The [resilience standard](docs/standards/resilience.md) has the tiers.

<details>
<summary><b>Resilience picture:</b> recovery tiers, failover and clean recovery</summary>

<p align="center">
  <img src="docs/images/resilience.svg" alt="Recovery tiers, failover from Sydney to Melbourne and clean recovery" width="100%">
</p>

</details>

### Enterprise tooling integration

The group's security and operations tools are not deployed by this repo. Built here: a read-only identity per tool per cloud from [one catalogue](policies/tooling/connectors.yaml), and log feeds to the SIEM. Designed but not built here: the agents themselves, such as Cortex XDR, which the [tooling spec](docs/spec/tooling.md) has baked into approved machine images and installed by each cloud's own agent manager, and connecting each tool, which is done in the tool and needs live validation.

<details>
<summary><b>The eight tools</b> and what each one does</summary>

| Tool | Role |
| --- | --- |
| Wiz | Cloud security posture and workload scanning |
| Microsoft Sentinel | SIEM for all three clouds |
| Cortex XDR | Endpoint detection and response |
| Qualys | Vulnerability management |
| Datadog | Monitoring and observability |
| CyberArk | Privileged access and secrets for apps and pipelines |
| JFrog Artifactory | Approved packages, images and modules |
| Venafi | Certificate lifecycle |

[`policies/tooling/capabilities.yaml`](policies/tooling/capabilities.yaml) maps all 23 capabilities in the tooling spec to where they're hooked in, with a status for each (built, a recorded manual step, or phase two), and the policy tests check that nothing is missing.

</details>

## Run it locally

Local validation and mocked infrastructure tests require no cloud credentials. They run against mocked providers and sample plans, so no cloud account is needed either. The first run needs internet access to download Terraform providers, modules and Python packages; exact versions are in the [compatibility matrix](docs/compatibility.md).

| To | You need |
| --- | --- |
| Run the Terraform tests (`scripts/check.sh`) | Terraform 1.17.3 |
| Run the policy tests and see where a team lands (`scripts/policy-test.sh`, `vend.py place`) | Python 3 with `pyyaml` and `jsonschema`, OPA and Checkov |

```sh
git clone https://github.com/euginevd/landing-zones.git && cd landing-zones
scripts/check.sh modules/aws/team-vpc                    # fmt, validate and the mocked tests for one module
scripts/policy-test.sh                                    # OPA, Checkov, schemas, placement, vending, tenant drift, control mapping
python3 scripts/vend.py place requests/teams/amla.yaml   # see where a sample team lands, and why
```

<details>
<summary><b>All the commands</b></summary>

| Command | What it does |
| --- | --- |
| `scripts/check.sh` | `terraform fmt`, `validate` and `test` on mocked providers, in every folder |
| `scripts/check.sh --changed` | Only the folders a change affects, and the folders that call them |
| `scripts/check.sh <folder>` | One folder or tree |
| `scripts/policy-test.sh` | OPA, Checkov and the repository's own checks on sample plans and request files |
| `scripts/tflint.sh` | tflint everywhere, or `--changed` |
| `python3 scripts/vend.py validate <request>` | Checks a request file against its schema and rules |
| `python3 scripts/vend.py place <request>` | Recommends a cloud and names any sign-offs |
| `python3 scripts/vend.py generate <request>` | Writes the tenant folders, or `--check` to report drift |
| `python3 scripts/readme-counts.py --write` | Updates the test counts in this README |

</details>

## Status and evidence

| State | What |
| --- | --- |
| Built and tested offline | All fifteen build steps in AWS, Azure and Google Cloud, in code, validated and tested against mocked providers and sample plans |
| Switched on | On every pull request: Terraform tests, tflint, OPA and Checkov, Trivy, Gitleaks, Semgrep, CodeQL, actionlint and zizmor, and request checks when a request changes. A signed SBOM on every merge. Secret scanning, push protection and the main branch ruleset |
| Built but switched off | Git and agent hooks, and the workflows for plan, apply, retirement, cost estimates, attestation and sandbox expiry. The [switch-on runbook](docs/runbooks/switch-on-guardrails.md) turns them on one at a time |
| Designed, not built | The ServiceNow request form, approval, pull request integration and ticket callback ([guide](docs/guides/servicenow.md)) |
| Not yet proven live | That each cloud honours the controls at runtime, and the DR tests. The [production guide](docs/guides/production.md) sets out what each stage has to prove, and [First deploy checks](docs/runbooks/first-deploy-checks.md) lists each check |
| Next | The sandbox rollout, then the phase-two tools connected ([roadmap](docs/roadmap.md), [changelog](CHANGELOG.md)) |

<details>
<summary><b>Three kinds of evidence,</b> and what each one proves</summary>

| Kind | What it proves | Status |
| --- | --- | --- |
| Terraform tests on mocked providers | Validates expected resource configuration and control assertions using mocked providers, for each layer, module, blueprint and tenant, including the threat controls above | 102 folders, 378 runs, pass |
| Policy tests on sample plans and requests | OPA and Checkov refuse insecure plans, placement and vending follow the rules, tenants match their requests, and every guardrail maps to a control | Pass |
| Tests in a live cloud | The clouds honour the controls at runtime: the sandbox rollout, DR tests and the phase-two tools | Next stage, in the production guide |

</details>

## Repository map

<p align="center">
  <img src="docs/images/map.svg" alt="Repository map of docs, vending, platform, policies and tests" width="100%">
</p>

<details>
<summary><b>What each folder holds</b></summary>

| Folder | What it holds |
| --- | --- |
| [`docs/`](docs/) | Intent, specs, decision records, standards, runbooks and guides |
| [`requests/`](requests/) | Team request files, migration waves, their schemas and the placement policy |
| [`platform/`](platform/) | Each cloud's layers, `00-bootstrap` to `60-transitional`, plus `shared/` for Entra |
| [`modules/`](modules/) | Building blocks per cloud, each with its own tests |
| [`blueprints/`](blueprints/) | Modules bundled per workload type and cloud |
| [`tenants/`](tenants/) | Generated folders, one per app, cloud, environment and region |
| [`templates/`](templates/) | Starter files for each vended team repo |
| [`policies/`](policies/) | Guardrail catalogues, control mapping, tool connectors, backup tiers, OPA and Checkov rules, exceptions |
| [`scripts/`](scripts/) | Checks, vending, pipeline helpers and GitHub settings as scripts |
| [`tests/`](tests/) | Shared mocks and sample plans for the policy tests |
| [`agents/`](agents/), [`AGENTS.md`](AGENTS.md) | Rules, skills and prompts for AI coding agents |

Tenants call blueprints, blueprints call modules, and nothing calls a tenant.

</details>

The [docs map](docs/README.md) lists every page by type.

## Companion resources

The [Cloud security handbook](https://arcvault.com.au/resources/cloud-security/) explains the method behind this platform for any cloud, and its worked example follows one request through this repo.

[aml-agents](https://github.com/euginevd/aml-agents) is an app designed for this platform: AI agents that gather evidence on money laundering alerts and draft reports, with an analyst making every decision. The [enterprise view](https://github.com/euginevd/aml-agents/blob/main/docs/images/enterprise.svg) shows how the two fit together, and the [AI Security Handbook](https://arcvault.com.au/ai) is the guidance behind it.

[arch-desk](https://github.com/euginevd/arch-desk) is the first web app designed for it, and the first app the group owns: AI agents review solution designs, and people approve them. [Its request](requests/teams/arch.yaml) switches on AI and a PostgreSQL database, and names the two outside services it may reach: Microsoft sign-in and GitHub.

---

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Changelog](CHANGELOG.md)
