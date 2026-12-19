> [!IMPORTANT]
> **Disclaimer:** a repo like this is typically private; it's shown here as public for sharing purposes, with fictional names, policies and data for a fictional Australian bank. Every ID and address is a placeholder, and nothing here has been applied to a real cloud.

<div align="center">

# landing-zones

**Secure-by-default landing zones for AWS, Azure and GCP, in one Terraform monorepo.**<br>
Built for a fictional Australian bank in Sydney, Melbourne and Singapore. Teams ask with one request file; vending does the rest.

[![Terraform](https://img.shields.io/badge/Terraform-1.17.3-844FBA?logo=terraform&logoColor=white)](.terraform-version)
[![AWS provider](https://img.shields.io/badge/aws-6.75.0-232F3E?logo=amazonwebservices&logoColor=white)](platform/aws)
[![azurerm](https://img.shields.io/badge/azurerm-5.16.0-0078D4?logo=microsoftazure&logoColor=white)](platform/azure)
[![google](https://img.shields.io/badge/google-8.12.0-4285F4?logo=googlecloud&logoColor=white)](platform/gcp)
[![Tests](https://img.shields.io/badge/terraform%20test-85%20folders%2C%20188%20runs-2EA44F)](#test-it-without-a-cloud)
[![Guardrails](https://img.shields.io/badge/guardrails-built%2C%20switched%20off-E3B341)](docs/runbooks/switch-on-guardrails.md)
[![Licence](https://img.shields.io/badge/licence-MIT-blue)](LICENSE)

[How it works](#how-it-works) · [What a team gets](#what-a-team-gets) · [Guardrails](#guardrails) · [Layout](#layout) · [Test it](#test-it-without-a-cloud) · [Take it to production](docs/guides/production.md)

</div>

## Why

A bank running in three clouds needs the same answers in each: where data may live, who can change what, how logs are kept, how traffic is inspected, how keys are held, and how a new team gets started without a ticket queue. This repo is those answers as code. One intent ([docs/intent.md](docs/intent.md)), one spec per cloud, about a hundred decision records, and Terraform that follows them, tested end to end with mocked providers.

It's a reference you can read, run the tests on, and fork. It's kept current: providers, modules and actions are pinned to their latest releases going into 2027.

## How it works

```mermaid
flowchart LR
    subgraph Request
      R["requests/teams/*.yaml<br/>or ServiceNow"] --> P{"Placement policy<br/>(OPA)"}
    end
    P -->|AWS| T1["tenants/…/aws"]
    P -->|Azure| T2["tenants/…/azure"]
    P -->|GCP| T3["tenants/…/gcp"]
    T1 & T2 & T3 --> B["blueprints/<br/>ai-agent, …"]
    B --> M["modules/<br/>per cloud"]
    subgraph Platform["platform/&lt;cloud&gt; layers, applied in order"]
      direction TB
      L0[00 bootstrap] --> L1[10 org] --> L2[20 identity] --> L3[30 logging] --> L4[40 security] --> L5[50 network] --> L6[60 transitional]
    end
    B -. reads outputs .-> Platform
```

1. A team adds a request file (or raises it in ServiceNow). The placement policy recommends a cloud and names any sign-offs, and the platform team approves the pull request.
2. `scripts/vend.py` generates the tenant folders. Each one calls a blueprint pinned to a commit, so blueprint changes roll out team by team.
3. The pipeline plans every folder a change touches, in layer order, and applies on merge through each cloud's OIDC identity. No stored cloud keys anywhere.

## What a team gets

From one request file, in whichever cloud placement picks:

| | AWS | Azure | GCP |
| --- | --- | --- | --- |
| A home | Account in the Workloads OU, enrolled in Control Tower | Subscription in Corp or Online | Project in its environment folder |
| Network | VPC from IPAM on the regional hub | VNet from the IPAM pool on the Virtual WAN hub | Subnet in the environment's Shared VPC |
| Deploy identity | Role trusting only the team repo | Managed identity, federated to the team repo | Service account, federated to the team repo |
| People | Read-only through Identity Center | Reader through Entra | Viewer through Cloud Identity |
| AI agents | AgentCore with Bedrock in Australia | Foundry Agent Service via the private AI gateway | Agent Runtime via the private Apigee gateway |
| Backup and DR | By tier: active-active for critical prod | By tier | By tier |
| Repo | Created from `templates/team-repo` with a keyless deploy workflow | Same | Same |

## Guardrails

Fourteen guardrails, `GR-01` to `GR-14`, each written once in [docs/standards/guardrails.md](docs/standards/guardrails.md) and enforced natively in each cloud: SCPs and RCPs on AWS, Azure Policy through the ALZ library, Organization Policy and IAM deny on GCP. New ones start in a policy staging area, in audit, before going live. Existing estates come in through a Transitional area with guardrails in audit and a precondition that refuses to move them out until they're clean.

| | Day one | Phase two |
| --- | --- | --- |
| Where data lives | GR-01 regions, GR-08 customer data stays in Australia | GR-12 trusted identities and networks |
| Who can change things | GR-05 only the pipeline writes, GR-09 no long-lived keys | GR-11 approved services only |
| Data protection | GR-03 no public storage, GR-04 bank-owned keys | GR-10 encryption in transit, GR-14 backups by tier |
| Visibility | GR-06 logs can't be turned off, GR-07 required tags | GR-13 approved AI models only |
| Network | GR-02 no direct internet | |

The repo's own guardrails are built, and most are switched off on purpose, so the first build wasn't slowed down: Git and agent hooks, and eleven workflows (checks, OPA and Checkov, Trivy, Gitleaks, Semgrep, CodeQL, actionlint and zizmor, Infracost, SBOM, plan and apply). Secret scanning, push protection and a main ruleset for a single maintainer are on. [docs/runbooks/switch-on-guardrails.md](docs/runbooks/switch-on-guardrails.md) switches them on, one at a time.

## Layout

| Folder | What it holds |
| --- | --- |
| [`docs/`](docs/) | Intent, specs, decision records, standards, runbooks and guides |
| [`requests/`](requests/) | Team request files, migration waves, their schemas and the placement policy |
| [`platform/`](platform/) | Each cloud's layers, `00-bootstrap` to `60-transitional`, plus `shared/` for Entra |
| [`modules/`](modules/) | Building blocks per cloud, each with its own tests |
| [`blueprints/`](blueprints/) | Modules bundled per workload type and cloud |
| [`tenants/`](tenants/) | Generated folders, one per team, app, cloud, environment and region |
| [`templates/`](templates/) | Starter files for each vended team repo |
| [`policies/`](policies/) | Guardrail catalogues, tool connectors, backup tiers, OPA and Checkov rules, exceptions |
| [`scripts/`](scripts/) | Checks, vending, pipeline helpers and GitHub settings as scripts |
| [`tests/`](tests/) | Shared mocks and sample plans for the policy tests |
| [`agents/`](agents/), [`AGENTS.md`](AGENTS.md) | Rules, skills and prompts for coding agents |

Every leaf folder is one Terraform state. Platform layers apply in number order and read earlier layers through remote state; tenants call blueprints, blueprints call modules, and nothing calls a tenant.

## Test it without a cloud

Every layer, module, blueprint and tenant passes `terraform validate` and `terraform test` against mocked providers. Nothing needs a cloud account.

```sh
scripts/check.sh                  # fmt, validate and test every folder
scripts/check.sh platform/gcp     # or one tree
scripts/policy-test.sh            # OPA, Checkov, schemas, placement, tenant drift, tooling coverage
scripts/tflint.sh                 # tflint everywhere
```

You need Terraform 1.17.3 (`.terraform-version`); Python 3 with `pyyaml` and `jsonschema`, OPA and Checkov for the policy tests.

A few things the tests prove: a deliberately insecure change is refused by policy; a model outside the approved list is refused in every cloud; a critical prod app in one region fails the plan; a brownfield account can't leave Transitional until it's clean; an unapproved GCP service is refused at vending.

## Tools on top

The bank's tools (Wiz, Sentinel, Cortex XDR, Qualys, Datadog, Vault, Artifactory, Venafi and others) are never deployed here. The repo builds their hooks: a read-only identity per tool per cloud from [one catalogue](policies/tooling/connectors.yaml), agents on every server, log feeds to Sentinel. [`policies/tooling/capabilities.yaml`](policies/tooling/capabilities.yaml) maps all 24 capabilities in [docs/spec/tooling.md](docs/spec/tooling.md) to where they're hooked in, and the policy tests check it.

## Guides

1. [Taking it to production](docs/guides/production.md): forking it for a real organisation, what to replace, how to switch the guardrails on, and a staged rollout.
2. [Switching on the guardrails](docs/runbooks/switch-on-guardrails.md): hooks, workflows, rulesets and settings, in order.
3. [Runbooks](docs/runbooks/README.md): first deploy, DR tests, incident response, HSM activation and more.
4. [Decision records](docs/decisions/index.md): why each choice was made, per cloud.

## Licence

[MIT](LICENSE)
