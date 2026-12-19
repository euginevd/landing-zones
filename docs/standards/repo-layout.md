---
type: standard
owner: platform team
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Repo layout standard

Modules say what gets built, folders say where. The platform team owns the shared layers once per cloud, and every team gets its own folder generated from a request, so adding a team or project means adding a file, not writing code.

## Folders

```
landing-zones/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   ├── workflows/
│   ├── CODEOWNERS
│   └── pull_request_template.md
├── agents/
├── blueprints/
│   ├── ai-agent/
│   ├── data-platform/
│   └── web-app/
├── docs/
│   ├── policies/
│   │   └── information-security-policy.md
│   ├── runbooks/
│   ├── standards/
│   │   ├── backup.md
│   │   ├── compliance.md
│   │   ├── data-classification.md
│   │   ├── cost.md
│   │   ├── environments.md
│   │   ├── github.md
│   │   ├── guardrails.md
│   │   ├── iac.md
│   │   ├── identity.md
│   │   ├── keys-and-secrets.md
│   │   ├── naming.md
│   │   ├── placement.md
│   │   ├── resilience.md
│   │   └── tagging.md
│   ├── decisions/
│   │   ├── aws/
│   │   ├── azure/
│   │   ├── gcp/
│   │   └── README.md
│   ├── intent.md
│   └── spec/
│       ├── aws.md
│       ├── azure.md
│       ├── gcp.md
│       ├── identity.md
│       ├── network.md
│       └── tooling.md
├── modules/
│   ├── aws/
│   ├── azure/
│   ├── gcp/
│   └── shared/
├── platform/
│   ├── aws/
│   │   ├── 00-bootstrap/
│   │   ├── 10-org/
│   │   ├── 20-identity/
│   │   ├── 30-logging/
│   │   │   ├── melbourne/
│   │   │   ├── singapore/
│   │   │   └── sydney/
│   │   ├── 40-security/
│   │   ├── 50-network/
│   │   │   ├── melbourne/
│   │   │   ├── singapore/
│   │   │   └── sydney/
│   │   └── 60-transitional/
│   ├── azure/
│   ├── gcp/
│   └── shared/
├── policies/
│   ├── backup/
│   ├── checkov/
│   ├── controls/
│   ├── exceptions/
│   ├── guardrails/
│   ├── opa/
│   └── tagging/
├── requests/
│   ├── migrations/
│   ├── placement/
│   ├── schemas/
│   └── teams/
│       └── aml-agents.yaml
├── scripts/
├── templates/
│   └── team-repo/
├── tenants/
│   └── aml-agents/
│       └── aws/
│           ├── dev/
│           │   └── sydney/
│           └── prod/
│               ├── melbourne/
│               └── sydney/
├── tests/
│   ├── modules/
│   └── policies/
├── AGENTS.md
├── CONTRIBUTING.md
├── LICENSE
├── README.md
└── SECURITY.md
```

azure/ and gcp/ under platform/ have the same layers as aws/. The tenant shown is the AML agents app, as an example.

| Folder | What it holds |
| --- | --- |
| docs/ | intent.md, spec, decisions, standards, runbooks |
| agents/ | Shared skills and prompts for coding agents |
| .github/ | Workflows (disabled), CODEOWNERS, templates |
| requests/ | Team request files, their schema and the placement policy |
| modules/ | Small building blocks per cloud, versioned |
| blueprints/ | Bundles of modules for common workloads |
| templates/ | Starter files for each vended team repo |
| platform/ | Shared layers per cloud, owned by the platform team; shared/ holds the cross-cloud hooks, such as Entra groups, GitHub settings and the Wiz, Sentinel and Panorama connections |
| tenants/ | One folder per team, generated from requests |
| policies/ | Guardrails, tagging, backup and controls mapping |
| scripts/ | Setup and helper scripts |
| tests/ | Module tests and policy tests, run before every merge |

## Rules

- Every leaf folder is one Terraform state, so a change can only touch that slice.
- Platform layers apply in number order; tenants only read their outputs.
- Tenants call blueprints, blueprints call modules, and nothing calls a tenant.
- Tenants pin module versions, so a module change rolls out team by team.
- Tenant folders are generated from requests and never hand-edited; teams change them with a Modify request. CODEOWNERS gives platform/ and modules/ to the platform team, and policies/ to security engineering.
- A new cloud is a new folder under modules/, platform/ and the tenant path, with no change to the rest.
- Regional layers (network, logging, tenants) have a folder per region, so a new region is a new folder.

## Enforcement

- CODEOWNERS on each top-level folder; `scripts/vend.py generate --check` fails if a tenant folder drifts from its request.
- `scripts/affected.py` and `scripts/check.sh --changed` assume one state per leaf folder.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
