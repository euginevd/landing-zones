<div align="center">

# Enterprise Multi-Cloud Landing Zones

**Secure by design. Automated by default. Kept current.**

A reference architecture for AWS, Azure and Google Cloud landing zones, written as one Terraform monorepo for a fictional Australian bank.

[![Terraform](https://img.shields.io/badge/Terraform-1.17.3-844FBA?logo=terraform&logoColor=white)](.terraform-version)
[![AWS provider](https://img.shields.io/badge/aws-6.75.0-232F3E?logo=amazonwebservices&logoColor=white)](docs/compatibility.md)
[![azurerm](https://img.shields.io/badge/azurerm-5.16.0-0078D4?logo=microsoftazure&logoColor=white)](docs/compatibility.md)
[![google](https://img.shields.io/badge/google-8.12.0-4285F4?logo=googlecloud&logoColor=white)](docs/compatibility.md)
[![Offline tests](https://img.shields.io/badge/offline%20tests-86%20folders%2C%20226%20runs-2EA44F)](#engineering-assurance)
[![Deployment ready](https://img.shields.io/badge/deployment-ready-0B6B74)](docs/guides/production.md)
[![Runs locally](https://img.shields.io/badge/runs%20locally-no%20cloud%20account%20needed-0B6B74)](#quick-start)
[![Licence](https://img.shields.io/badge/licence-MIT-0B6B74)](LICENSE)

[Architecture](#architecture-overview) · [Guardrails](#security-guardrails) · [Identity and network](#identity-and-network) · [AI security](#ai-agent-security) · [Detection](#logging-and-detection) · [Resilience](#resilience) · [Vending](#workload-vending) · [Assurance](#engineering-assurance)

</div>

> [!NOTE]
> The bank is fictional, and so are its names, IDs, policies and data. A repo like this would normally be private. It's public so you can read it, run the tests and take what's useful.

## About this reference

I design cloud security and landing zones for enterprises. This is how I'd build them from scratch for a regulated Australian organisation, using each cloud's current services.

A bank in three clouds needs the same answers in each: where data may live, who can change what, how logs are kept, how traffic is inspected, how keys are held, and how a new team gets started without a ticket queue. This repo writes those answers down once, in [one intent](docs/intent.md), three cloud specs and a set of [decision records](docs/decisions/README.md), then implements them with each cloud's native controls. Every provider, module and action is pinned, and the [changelog](CHANGELOG.md) records each update.

## Start here

| You are | Read first |
| --- | --- |
| New to the repo | The [walkthrough](docs/guides/walkthrough.md): one request end to end, with a folder map |
| An architect | The [architecture vision](docs/intent.md), then the [decision records](docs/decisions/README.md) |
| An SRE or platform engineer | [AGENTS.md](AGENTS.md), the [runbooks](docs/runbooks/README.md) and the [delivery spec](docs/spec/delivery.md) |
| In security, risk or audit | The [guardrails](docs/standards/guardrails.md), the [control matrix](docs/standards/control-matrix.md) and the [trust boundaries](docs/standards/trust-boundaries.md) |
| Adopting it for your own organisation | The [production guide](docs/guides/production.md) and the [compatibility matrix](docs/compatibility.md) |

For anything else, the [docs map](docs/README.md) lists every page by type: [cloud specs](docs/spec/), [standards](docs/standards/README.md), [runbooks](docs/runbooks/README.md), the [roadmap](docs/roadmap.md) and the [production guide](docs/guides/production.md).

## Quick start

You need Terraform 1.17.3, Python 3 with `pyyaml` and `jsonschema`, and OPA and Checkov for the policy tests. Exact versions are in the [compatibility matrix](docs/compatibility.md). No cloud account is needed: every test runs against mocked providers.

```sh
git clone https://github.com/euginevd/landing-zones.git && cd landing-zones
scripts/check.sh modules/aws/team-vpc                    # fmt, validate and the mocked tests for one module
scripts/policy-test.sh                                    # OPA, Checkov, schemas, placement, vending, tenant drift, control mapping
python3 scripts/vend.py place requests/teams/amla.yaml   # see where a sample team lands, and why
```

## Architecture overview

<p align="center">
  <img src="docs/images/overview.svg" alt="Platform overview in four sections. Governed delivery: request, pull request, policy checks, review and merge, then plan and apply, deployed keyless through OIDC. Cloud landing zones in AWS, Azure and Google Cloud, each in a Sydney and Melbourne region pair, with the same building blocks on native services: hierarchy and guardrails, identity and access, connectivity, security, the workload landing zone, and an optional AI and agents blueprint. Secure by design for every cloud: guardrails first, zero trust by default, keyless everywhere, evidence by default, AI agent controls, post-quantum ready encryption, data residency, exceptions in Git and control mappings. Enterprise shared services connected to every cloud: security operations, platform tools and on-premises data centres" width="100%">
</p>

Each cloud gets its own native landing zone, not a lowest-common-denominator abstraction. More diagrams, from the enterprise view to brownfield migration, are in [docs/architecture.md](docs/architecture.md).

### Architecture principles

The full set is in the [architecture vision](docs/intent.md).

| Principle | What it means here |
| --- | --- |
| One intent, native controls | Each requirement is written once and enforced with the cloud's own control: SCPs and RCPs, Azure Policy, Organization Policy and IAM deny |
| Secure by default | Guardrails apply from the first account, subscription or project. Exceptions are files in Git, with an owner and an expiry |
| Keyless delivery | Pipelines deploy through OIDC federation. No long-lived cloud keys exist anywhere (GR-09) |
| Everything through a pull request | Platform, policy and team changes are reviewed in Git. The pipeline is the only writer to production (GR-05, with the gaps listed in the guardrail catalogue) |
| Small blast radius | Every leaf folder is its own state. Tenants pin blueprints to a commit, so changes roll out team by team |
| Brownfield is a first-class path | Existing estates land in a Transitional area in audit mode, and can't leave until they pass the guardrails |
| Australian data stays in Australia | Customer data stays in Sydney and Melbourne. Singapore holds no Australian customer data (GR-01, GR-08) |

### Platform layers

Each cloud has the same seven layers, applied in number order, each in its own Terraform state. A layer reads the outputs of the layers before it and never writes to them. [Decision 0007](docs/decisions/0007-layers.md) has the reasoning.

<!-- Image to come: docs/images/layers.svg, the seven layers across AWS, Azure and Google Cloud -->

| Layer | What it builds |
| --- | --- |
| `00-bootstrap` | State storage, pipeline identities and OIDC trust. Run once by hand |
| `10-org` | OUs, management groups or folders, and the platform accounts |
| `20-identity` | Entra ID federation, access groups and permission sets |
| `30-logging` | Central logs and the security data lake, per region |
| `40-security` | Guardrails, security services and backup |
| `50-network` | IP plan, core network, inspection, ingress and hybrid links, per region |
| `60-transitional` | Intake for existing accounts, subscriptions and projects, in audit mode |

Team tenants sit outside the layers and only read platform outputs. Each cloud's README has its layer list plus network and identity diagrams: [AWS](platform/aws/README.md), [Azure](platform/azure/README.md), [Google Cloud](platform/gcp/README.md).

## Security guardrails

<!-- Image to come: docs/images/guardrails.svg, one guardrail intent to each cloud's native control to the policy test that proves it -->

Fourteen guardrails, `GR-01` to `GR-14`, are written once in [docs/standards/guardrails.md](docs/standards/guardrails.md), which also shows where each one stops: what the cloud refuses, what only the pipeline catches, and what is detective only.

| Domain | Day one | Phase two |
| --- | --- | --- |
| Data residency | GR-01 approved regions, GR-08 customer data stays in Australia | GR-12 trusted identities and networks |
| Change control | GR-05 only the pipeline writes, GR-09 no long-lived keys | GR-11 approved services only |
| Data protection | GR-03 no public storage, GR-04 bank-owned keys | GR-10 encryption in transit, GR-14 backups by tier |
| Visibility | GR-06 logs can't be turned off, GR-07 required tags | GR-13 approved AI models only |
| Network | GR-02 no direct internet | |

New guardrails start in a policy staging area in audit mode, and each enforcement mechanism has its own rollback. The [control matrix](docs/standards/control-matrix.md) maps every guardrail to APRA CPS 234 and CPS 230, the ISM, the Essential Eight, ASD's AI guidance, CIS and the Privacy Act, as a starting point for a bank's own assessment, not as evidence of compliance.

### Threats and controls

Each threat is stopped by a control outside the team's reach, and each control has a test. The [trust boundaries](docs/standards/trust-boundaries.md) page has the full list and the risk left over.

| Threat | Control | Tested by |
| --- | --- | --- |
| A team deploys public storage or into an unapproved region | GR-01 and GR-03 as SCPs, Azure Policy and Organization Policy, plus OPA and Checkov on every plan | Insecure sample plans in [`tests/policies/insecure`](tests/policies/insecure), refused in all three clouds |
| A pull request deploys before review | Deploy identities trust only `main` or a GitHub environment, never `pull_request` or wildcards | `modules/aws/github-oidc-roles`, `modules/gcp/github-wif` and Azure subscription vending tests |
| A deploy identity widens its own access | An SCP stops anyone but the platform role, vending and break-glass changing pipeline roles or OIDC trust | `deploy_roles_cannot_change_their_own_trust` in AWS `40-security` |
| A workflow input injects shell, or untrusted code gets secrets | Inputs reach scripts only through `env`; no `pull_request_target` or `workflow_run` | [`scripts/check-trust-boundaries.py`](scripts/check-trust-boundaries.py) and its bad samples |
| One team reaches another team's cloud or state | Each deploy identity writes only its own account, subscription or project, and its own state | Blueprint and tenant tests |
| An agent calls a model outside the approved list | GR-13 in each cloud, and the AI gateway exposes only approved models | `40-security` tests in all three clouds, and the GCP gateway tests |
| An exposed brownfield account joins the main estate | It stays in Transitional, in audit mode, until it passes the guardrails | `unready_account_cannot_move` and `exposed_or_overlapping_account_cannot_move` in each `60-transitional` |

## Identity and network

People sign in through Entra ID with phishing-resistant MFA, such as passkeys, and nobody holds standing admin. Pipelines deploy through GitHub OIDC with no stored keys, every AI agent gets its own identity, and break-glass accounts raise an alert when used. Traffic is private by default: hub and spoke in Sydney and Melbourne, inspection in every cloud, private endpoints, and DNS filtering on every network. The [identity](docs/spec/identity.md) and [network](docs/spec/network.md) specs have the detail.

<p align="center">
  <img src="docs/images/identity.svg" alt="Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert" width="100%">
</p>

<p align="center">
  <img src="docs/images/network.svg" alt="Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints" width="100%">
</p>

## AI agent security

The platform gives agent workloads a controlled place to run. It can't decide what an agent should be allowed to do, so the [AI agent standard](docs/standards/ai-agents.md) splits the work into a contract.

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

Content filtering (Bedrock Guardrails, Azure AI Content Safety, Model Armor) runs on every call as a backstop, not a substitute for the app's own checks.

## Logging and detection

Every cloud collects its logs centrally, keeps them locked, raises findings with its own security services, and sends both to Microsoft Sentinel. Detection rules are code with tests, evidence is signed and kept immutable, and every incident's lessons become new detections.

<p align="center">
  <img src="docs/images/logging.svg" alt="Logging and detection in AWS, Azure and Google Cloud, side by side in five stages. Collect: organisation CloudTrail and AWS Config, Azure resource, activity and Entra ID diagnostic settings by policy, and Google Cloud organisation log sinks and Data Access audit logs, with GR-06 blocking unauthorised changes. Retain and protect: a locked archive in each cloud with customer-managed keys, kept seven years by bank policy. Detect: GuardDuty, Security Hub, Inspector, Macie and Detective; Defender for Cloud and Microsoft Defender for AI Services; Security Command Center and its AI Protection, with emergency access alerts to SecOps. Correlate: Microsoft Sentinel takes logs and findings through its AWS S3 connector, diagnostic settings and the Defender XDR connector, and Pub/Sub with Entra workload identity, and its detection rules are code, tested in CI, with ingestion health rules. Respond: SOC triage, immutable evidence with a signed evidence manifest and chain of custody, and lessons that become new detections" width="100%">
</p>

## Resilience

Each workload gets a recovery tier with bank-defined targets. Critical and important tiers rest on replication to Melbourne, every tier keeps locked backups, and failover routes traffic to healthy recovery capacity. The [resilience standard](docs/standards/resilience.md) has the tiers.

<p align="center">
  <img src="docs/images/resilience.svg" alt="Resilience in AWS, Azure and Google Cloud, side by side. 1 Tiers: bank-defined targets: critical runs active-active in Sydney and Melbourne with a 15 minute RTO and 5 minute RPO; important runs warm standby in Melbourne with 4 hours and 1 hour; standard restores from immutable backups with 24 hours and 24 hours. 2 Fail over from Sydney to Melbourne: ARC Region switch, Aurora and DynamoDB global data, and Resilience Hub on AWS; Front Door, Cosmos DB and SQL failover groups, and Resiliency in Azure; the Application Load Balancer, Cloud SQL and Spanner replicas, and the Backup and DR console on Google Cloud. 3 Back up: backup policies by tag or label, locked central vaults copied to Melbourne, a logically air-gapped vault with multi-party approval on AWS, multi-user authorisation on Azure, and restricted vault access with enforced retention on Google Cloud, plus Commvault and keys usable in Melbourne. 4 Recover clean after ransomware: isolate, restore into a clean recovery environment in Melbourne, scan, then cut over. 5 Prove against APRA CPS 230: critical operations, tolerance levels, the testing program, service provider disruption, and notifying APRA within 24 hours." width="100%">
</p>

## Workload vending

<p align="center">
  <img src="docs/images/vending.svg" alt="Multi-cloud account vending in three lanes. ServiceNow: submit request, business approval, the GitHub integration, one audit trail, a change record authorised before every prod apply, and close. GitHub: the pull request (or a direct GitHub request), validate and place with schema, OPA placement and plan checks, platform approval and merge, provision with plan, prod approval and apply, then verify and hand over. Cloud: one AWS account, Azure subscription or Google Cloud project on the landing zone foundation" width="100%">
</p>

1. **Submit.** A team asks for a new cloud environment in ServiceNow. The app code pulls the owner, cost centre, data class and criticality from the CMDB.
2. **Approve.** The app owner approves, with security and risk added when the data class or criticality needs it. A rejected request never reaches GitHub.
3. **Pull request.** ServiceNow's GitHub integration, a GitHub App on this repo only, adds the request file under [`requests/teams/`](requests/teams/) on its own branch and links the PR to the ticket. Engineers and migration waves can raise the same file directly, through the same gates.
4. **Validate and place.** The JSON schema checks the request, the [placement policy](requests/placement/placement.rego) (OPA) recommends a cloud and names any sign-offs, and the plan is checked by OPA guardrails, Checkov and a cost estimate.
5. **Review and merge.** The platform team confirms the cloud, and [`scripts/vend.py`](scripts/vend.py) writes the tenant folders, each calling a blueprint pinned to a commit.
6. **Provision.** The pipeline plans each tenant folder, raises a change record, waits for production approval, then applies that plan through the cloud's OIDC deploy identity.
7. **Verify and hand over.** Deployment, guardrails and access are checked, and the result goes back to the ticket.
8. **Close.** The ticket records the cloud ID, team repo and access group, and closes only after deployment and verification succeed.

What a team gets from one request:

| Capability | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| Isolation | Account in the Workloads OU, enrolled in Control Tower | Subscription in Corp or Online | Project in its environment folder |
| Network | On request: a private VPC from IPAM, attached to the Cloud WAN hub, with no internet access | VNet from the IPAM pool on the Virtual WAN hub | Subnet in the environment's Shared VPC |
| Deploy identity | Role trusting only the team repo | Managed identity, federated to the team repo | Service account, federated to the team repo |
| People | Read-only through Identity Center | Reader through Entra | Viewer through Cloud Identity |
| AI agents | AgentCore with Bedrock in Australia | Foundry Agent Service through the private AI gateway | Agent Runtime through the private Apigee gateway |
| Backup and DR | Backup policies and a second region by tier | By tier | By tier |
| Team repo | Created from [`templates/team-repo`](templates/team-repo) with a keyless deploy workflow | Same | Same |

## Enterprise security integration

The bank's security and operations tools are not deployed by this repo. It builds the hooks they need: a read-only identity per tool per cloud from [one catalogue](policies/tooling/connectors.yaml), agents baked into every server, and log feeds to the SIEM.

| Tool | Role |
| --- | --- |
| Wiz | Cloud security posture and workload scanning |
| Microsoft Sentinel | SIEM for all three clouds |
| Cortex XDR | Endpoint detection and response |
| Qualys | Vulnerability management |
| Datadog | Monitoring and observability |
| HashiCorp Vault | Secrets for apps and pipelines |
| JFrog Artifactory | Approved packages, images and modules |
| Venafi | Certificate lifecycle |

[`policies/tooling/capabilities.yaml`](policies/tooling/capabilities.yaml) maps all 24 capabilities in the [tooling spec](docs/spec/tooling.md) to where they're hooked in, and the policy tests check that nothing is missing.

## Repository structure

<p align="center">
  <img src="docs/images/map.svg" alt="Repository architecture in four sections. Architecture and design: the docs folders. Tenant vending: team requests from ServiceNow or GitHub are input to scripts/vend.py, which writes the tenant folders after a reviewed pull request; tenants call blueprints, which call modules. Multi-cloud platform foundation: policies apply to every area; new workload landing zones and brownfield onboarding are built on eight foundation areas that are the same in every cloud (platform automation, organisation, identity and access, security operations, connectivity, data protection, resilience, and cost and governance), each tagged with the folders that build it, across Sydney, Melbourne and Singapore. Engineering assurance and delivery: tests, scripts, workflows, the team repo template and agent rules apply across the repository" width="100%">
</p>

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

## Engineering assurance

Every layer, module, blueprint and tenant passes `terraform validate` and `terraform test` against mocked providers, so nothing needs a cloud account.

```sh
scripts/check.sh                  # fmt, validate and test every folder
scripts/check.sh --changed        # only the folders a change affects, and their callers
scripts/tflint.sh                 # tflint everywhere
```

Three kinds of evidence, kept apart so none is mistaken for another:

| Kind | What it shows | Status |
| --- | --- | --- |
| Terraform tests on mocked providers | Each layer, module, blueprint and tenant builds what it should, and the [threat controls](#threats-and-controls) are configured | 86 folders, 226 runs, pass |
| Policy tests on sample plans and requests | OPA and Checkov refuse insecure plans, placement and vending follow the rules, tenants match their requests, and every guardrail maps to a control | Pass |
| Tests in a live cloud | The clouds honour the controls at runtime: the sandbox rollout, DR tests and the phase-two tools | Not yet run. The [production guide](docs/guides/production.md) sets them out |

> [!IMPORTANT]
> This code has not been deployed to a live cloud. Offline validation shows the code is consistent and that policy refuses what it should, but it does not establish runtime control effectiveness or production readiness. The [production guide](docs/guides/production.md) covers what to replace, test and prove before real use.

### Status

| | |
| --- | --- |
| Built and tested offline | All fifteen build steps in AWS, Azure and Google Cloud, in code, validated and tested against mocked providers and sample plans |
| On | Secret scanning, push protection and the main branch ruleset |
| Built but switched off | Git and agent hooks, and eleven workflows: checks, OPA and Checkov, Trivy, Gitleaks, Semgrep, CodeQL, actionlint and zizmor, Infracost, SBOM, plan and apply. The [switch-on runbook](docs/runbooks/switch-on-guardrails.md) turns them on one at a time |
| Next | Deployment to a live cloud and the phase-two tools connected for real. See the [roadmap](docs/roadmap.md) and the [changelog](CHANGELOG.md) |

## Companion project

[aml-agents](https://github.com/euginevd/aml-agents) is a workload built on this platform: AI agents that gather evidence on anti-money laundering alerts and draft suspicious matter reports on Amazon Bedrock AgentCore, with an analyst making every decision. It runs in the AWS accounts this repo vends for the app code `amla`, and shows what a team does with what it gets here.

---

[Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Code of conduct](CODE_OF_CONDUCT.md) · [Changelog](CHANGELOG.md)
