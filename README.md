<div align="center">

# Enterprise Multi-Cloud Landing Zones

**Secure by design. Automated by default. Built for 2027.**

A reference architecture for AWS, Azure and Google Cloud landing zones, written as one Terraform monorepo for a fictional Australian bank.

[![Terraform](https://img.shields.io/badge/Terraform-1.17.3-844FBA?logo=terraform&logoColor=white)](.terraform-version)
[![AWS provider](https://img.shields.io/badge/aws-6.75.0-232F3E?logo=amazonwebservices&logoColor=white)](docs/compatibility.md)
[![azurerm](https://img.shields.io/badge/azurerm-5.16.0-0078D4?logo=microsoftazure&logoColor=white)](docs/compatibility.md)
[![google](https://img.shields.io/badge/google-8.12.0-4285F4?logo=googlecloud&logoColor=white)](docs/compatibility.md)
[![Offline tests](https://img.shields.io/badge/offline%20tests-86%20folders%2C%20218%20runs-2EA44F)](#engineering-assurance)

[Architecture](#architecture-overview) · [Vending](#workload-vending) · [Guardrails](#security-guardrails) · [AI workloads](#ai-and-agentic-workloads) · [Assurance](#engineering-assurance) · [Production guide](docs/guides/production.md)

</div>

> [!NOTE]
> The bank is fictional, and so are its names, IDs, policies and data. A repo like this would normally be private. I've made it public so you can read it, run the tests and take what's useful.

## About this reference

I design cloud security and landing zones for a living. This is how I'd build them for a regulated Australian organisation going into 2027, starting fresh, with what I've learned from that work and the services each cloud offers now.

A bank running in three clouds needs the same answers in each: where data may live, who can change what, how logs are kept, how traffic is inspected, how keys are held, and how a new team gets started without a ticket queue. This repo writes those answers down once, in [one intent](docs/intent.md), three cloud specs and 113 decision records, then implements them in each cloud's native controls.

I keep it current. Providers, modules and actions are pinned to their latest releases, and the [changelog](CHANGELOG.md) records what changed and why.

## Architecture overview

<p align="center">
  <img src="docs/images/architecture-overview.webp" alt="One security intent with three cloud-native implementations: platform layers 00 to 60, and AWS, Azure and Google Cloud columns for governance, network, workloads and AI, sharing Entra ID, Sentinel and on-premises connectivity" width="100%">
</p>

Each cloud gets its own native landing zone, not a lowest-common-denominator abstraction. What stays the same is the intent, the guardrails, the naming and tagging, and the way teams ask for a home. Seven more diagrams, from the enterprise view to brownfield migration, are in [docs/architecture.md](docs/architecture.md).

### Architecture principles

| Principle | What it means here |
| --- | --- |
| One intent, native controls | Each requirement is written once and enforced with the cloud's own control: SCPs and RCPs, Azure Policy, Organization Policy and IAM deny |
| Secure by default | Guardrails apply from the first account, subscription or project. Exceptions are files in Git, with an owner and an expiry |
| Keyless delivery | Pipelines deploy through OIDC federation. No long-lived cloud keys exist anywhere (GR-09) |
| Everything through a pull request | Platform, policy and team changes are reviewed in Git. The pipeline is the only writer to production (GR-05, with the gaps listed in the guardrail catalogue) |
| Small blast radius | Every leaf folder is its own state. Tenants pin blueprints to a commit, so changes roll out team by team |
| Brownfield is a first-class path | Existing estates land in a Transitional area in audit mode, and can't leave until they're clean |
| Australian data stays in Australia | Sydney and Melbourne for customer data, with Singapore only for non-customer workloads (GR-01, GR-08) |

### Platform layers

Each cloud has the same seven layers. They apply in number order, and each reads the ones before it through remote state.

| Layer | Purpose | AWS | Azure | Google Cloud |
| --- | --- | --- | --- | --- |
| `00-bootstrap` | State, pipeline identities, the organisation root | Organizations, state bucket, OIDC roles | State storage, deploy identities | Bootstrap folder and project, state bucket, Workload Identity Federation |
| `10-org` | Hierarchy and guardrails | OUs, Control Tower, SCPs and RCPs | Management groups and Azure Policy through the ALZ library | Folders, Organization Policy, IAM deny |
| `20-identity` | People and privileged access | IAM Identity Center | Entra ID, Conditional Access, PIM | Cloud Identity, Privileged Access Manager |
| `30-logging` | Central, tamper-resistant logs | Organisation CloudTrail to a locked archive | Log Analytics and archive storage with locks | Organisation log sinks |
| `40-security` | Detection, keys and posture | GuardDuty, Security Hub, Inspector, Macie, KMS | Defender for Cloud, Key Vault and Managed HSM | Security Command Center, Cloud KMS, VPC Service Controls |
| `50-network` | Hub, inspection and hybrid links | Cloud WAN, IPAM, Network Firewall | Virtual WAN, IPAM, Azure Firewall | Shared VPC, Cloud NGFW |
| `60-transitional` | Landing area for existing estates | Transitional OU | Transitional management group | Transitional folder |

Entra ID, shared by all three clouds, lives in [`platform/shared/entra`](platform/shared/entra).

## Workload vending

<p align="center">
  <img src="docs/images/workload-vending.webp" alt="Workload vending in five steps: request, policy, approval, generate, provision, ending in an account, subscription or project that is ready to build" width="100%">
</p>

1. **Request.** A team adds one YAML file under [`requests/teams/`](requests/teams/), or raises the same request in ServiceNow.
2. **Policy.** The JSON schema checks the request, and the [placement policy](requests/placement/placement.rego) (OPA) recommends a cloud and names any sign-offs.
3. **Approval.** The platform team reviews and approves the pull request.
4. **Generate.** [`scripts/vend.py`](scripts/vend.py) writes the tenant folders. Each one calls a blueprint pinned to a commit.
5. **Provision.** The pipeline plans every affected folder and applies on merge, through each cloud's OIDC deploy identity.

What a team gets from one request:

| Capability | AWS | Azure | Google Cloud |
| --- | --- | --- | --- |
| A home | Account in the Workloads OU, enrolled in Control Tower | Subscription in Corp or Online | Project in its environment folder |
| Network | On request: a private VPC from IPAM, attached to the Cloud WAN hub, with no internet access | VNet from the IPAM pool on the Virtual WAN hub | Subnet in the environment's Shared VPC |
| Deploy identity | Role trusting only the team repo | Managed identity, federated to the team repo | Service account, federated to the team repo |
| People | Read-only through Identity Center | Reader through Entra | Viewer through Cloud Identity |
| AI agents | AgentCore with Bedrock in Australia | Foundry Agent Service through the private AI gateway | Agent Runtime through the private Apigee gateway |
| Backup and DR | Backup policies and a second region by tier | By tier | By tier |
| Team repo | Created from [`templates/team-repo`](templates/team-repo) with a keyless deploy workflow | Same | Same |

## Security guardrails

Fourteen guardrails, `GR-01` to `GR-14`, are written once in [docs/standards/guardrails.md](docs/standards/guardrails.md) and enforced natively in each cloud. That file also lists where each one stops: what is native, what only the pipeline catches, and what is detective only.

| Domain | Day one | Phase two |
| --- | --- | --- |
| Data residency | GR-01 approved regions, GR-08 customer data stays in Australia | GR-12 trusted identities and networks |
| Change control | GR-05 only the pipeline writes, GR-09 no long-lived keys | GR-11 approved services only |
| Data protection | GR-03 no public storage, GR-04 bank-owned keys | GR-10 encryption in transit, GR-14 backups by tier |
| Visibility | GR-06 logs can't be turned off, GR-07 required tags | GR-13 approved AI models only |
| Network | GR-02 no direct internet | |

New guardrails start in a policy staging area in audit mode, and each enforcement mechanism has its own rollback. The [control matrix](docs/standards/control-matrix.md) maps every guardrail to APRA CPS 234 and CPS 230, the ISM, the Essential Eight, ASD's AI guidance, CIS and the Privacy Act, as a starting point for a bank's own assessment, not as evidence of compliance.

## AI and agentic workloads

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

Platform layers read earlier layers. Tenants call blueprints, blueprints call modules, and nothing calls a tenant.

## Engineering assurance

Every layer, module, blueprint and tenant passes `terraform validate` and `terraform test` against mocked providers, so nothing needs a cloud account.

```sh
scripts/check.sh                  # fmt, validate and test every folder
scripts/check.sh --changed        # only the folders a change affects, and their callers
scripts/policy-test.sh            # OPA, Checkov, schemas, placement, vending, tenant drift, control mapping
scripts/tflint.sh                 # tflint everywhere
```

You need Terraform 1.17.3, plus Python 3 with `pyyaml` and `jsonschema`, OPA and Checkov for the policy tests. Exact versions are in [docs/compatibility.md](docs/compatibility.md).

Some of what the tests prove: a deliberately insecure change is refused by policy, a model outside the approved list is refused in every cloud, a critical prod app in one region fails the plan, a brownfield account can't leave Transitional until it's clean, and an unapproved GCP service is refused at vending.

The repo's own guardrails are built but switched off, so each can be turned on in an order that suits the team: Git and agent hooks, and eleven workflows (checks, OPA and Checkov, Trivy, Gitleaks, Semgrep, CodeQL, actionlint and zizmor, Infracost, SBOM, plan and apply). Secret scanning, push protection and a main branch ruleset are already on. [The switch-on guide](docs/runbooks/switch-on-guardrails.md) covers the rest, one at a time.

> [!IMPORTANT]
> This code has not been deployed to a live cloud. Offline validation shows the code is consistent and that policy refuses what it should, but it does not establish runtime control effectiveness or production readiness. The [production guide](docs/guides/production.md) covers what to replace, test and prove before real use.

## Architecture documentation

| Document | What it covers |
| --- | --- |
| [Intent](docs/intent.md) | What's being built and why. Everything else follows it |
| [Architecture diagrams](docs/architecture.md) | Enterprise view, layers, vending, network, identity and brownfield migration |
| [Cloud specs](docs/spec/) | AWS, Azure and Google Cloud, plus identity, network and tooling |
| [Decision records](docs/decisions/index.md) | Why each choice was made, per cloud |
| [Guardrail catalogue](docs/standards/guardrails.md) | GR-01 to GR-14, enforcement boundaries and lifecycle |
| [Control matrix](docs/standards/control-matrix.md) | Guardrails mapped to frameworks, with evidence and limits |
| [Trust boundaries](docs/standards/trust-boundaries.md) | Who and what can cross each boundary, and the tests that prove it |
| [AI agent standard](docs/standards/ai-agents.md) | The platform and app owner contract for agent workloads |
| [Production guide](docs/guides/production.md) | Forking it for a real organisation, and a staged rollout |
| [Runbooks](docs/runbooks/README.md) | First deploy, DR tests, incident response, the AI kill switch and more |

## Licence

[MIT](LICENSE)
