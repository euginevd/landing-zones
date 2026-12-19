---
type: explanation
owner: platform team
status: current
last-reviewed: 2026-12-19
---

# Architecture diagrams

Each diagram is drawn from the specs and code it links to; where they differ, the specs win.

## 1. Enterprise view

Three clouds, one set of rules. Intent and standards are written once; each cloud enforces them natively; teams consume them through vending. Trust boundaries are dashed.

```mermaid
flowchart TB
    subgraph Repo["landing-zones repo: single source of truth"]
      I["docs/intent.md<br/>standards, GR-01 to GR-14"] --> P["policies/<br/>OPA, Checkov, control matrix"]
      I --> C["platform/ per cloud<br/>native guardrails"]
    end
    subgraph Pipeline["GitHub Actions, OIDC only"]
      PL["plan: read-only identity"] --> AP["apply: deploy identity,<br/>saved and attested plan"]
    end
    Repo --> Pipeline
    subgraph AWS["AWS organisation"]
      A1["SCPs, RCPs, tag policies"] --> A2["team accounts"]
    end
    subgraph AZ["Azure tenant"]
      Z1["ALZ policies"] --> Z2["team subscriptions"]
    end
    subgraph GCP["GCP organisation"]
      G1["org policies, IAM deny,<br/>VPC Service Controls"] --> G2["team projects"]
    end
    AP -.-> AWS & AZ & GCP
    E["Entra ID: one identity for people"] -.-> AWS & AZ & GCP
    S["SIEM: Sentinel"] <-.- AWS & AZ & GCP
    O["On-premises"] --- PL2["Direct Connect, ExpressRoute,<br/>Interconnect, all MACsec"] --- AWS & AZ & GCP
```

Specs: [identity](spec/identity.md), [network](spec/network.md), [guardrails](standards/guardrails.md), [trust boundaries](standards/trust-boundaries.md).

## 2. Workload vending

One request file becomes an account, subscription or project, a repo and a deploy identity, with a person deciding at two points.

```mermaid
sequenceDiagram
    actor Team
    participant SN as ServiceNow
    participant Repo as landing-zones PR
    participant OPA as Schema and placement policy
    participant Platform as Platform team
    participant Vend as vend.py and apply
    Team->>SN: Request (app, data class, criticality, regions)
    SN->>Repo: requests/teams/app.yaml on a branch
    Repo->>OPA: Validate, recommend a cloud
    OPA-->>Repo: Placement and plan as a PR comment
    Platform->>Repo: Keep or override the cloud, approve, merge
    Repo->>Vend: Generate tenants/app/cloud/env/region
    Vend->>Vend: Plan, approve in prod environment, apply saved plan
    Vend-->>Team: Account, repo aml-agents, OIDC deploy role, read-only group
    Vend-->>SN: Account ID and access group, ticket closed
```

Specs: [placement](standards/placement.md), [naming](standards/naming.md), [vending](spec/delivery.md#vending).

## 3. Guardrail lifecycle

Every control starts in audit, is proved in a staging area, then enforced. Exceptions are recorded, owned and expire.

```mermaid
stateDiagram-v2
    [*] --> Defined: GR ID in guardrails.md, control matrix entry
    Defined --> Tested: insecure sample must fail, secure must pass
    Tested --> Audit: Policy Staging, detect only
    Audit --> Enforced_staging: deny in Policy Staging
    Enforced_staging --> Live: promoted to every account, subscription and project
    Live --> Exception: policies/exceptions/ with owner and expiry
    Exception --> Live: expired or fixed
    Live --> Reviewed: yearly review of residual gaps
    Reviewed --> Live
```

Specs: [guardrails](standards/guardrails.md), [control matrix](standards/control-matrix.md), [switch-on runbook](runbooks/switch-on-guardrails.md).

## 4. AI agent landing zone

Agents reach approved models and registered tools only through the AI gateways, under their own identities, with a kill switch the platform controls.

```mermaid
flowchart LR
    subgraph Team["Team account, subscription or project"]
      AG["Agent runtime<br/>AgentCore, Foundry Agent Service, Agent Engine"]
      ID["Agent identity, one per agent<br/>(no keys, GR-09)"]
      EV["evals/run.sh<br/>gate before deploy"]
      AG --- ID
    end
    subgraph Platform["AI platform"]
      GW["AI gateway<br/>token limits per team, content filters,<br/>kill switch"]
      TG["Tool gateway<br/>registered MCP servers only"]
      M["Approved models, GR-13<br/>Australian regions"]
      L["Invocation and gateway logs<br/>to the log archive and SIEM"]
    end
    AG -->|"private endpoint"| GW --> M
    AG -->|"private endpoint"| TG
    GW --> L
    TG --> L
    Owner["App owner:<br/>human approvals, business rules"] -.-> AG
```

Specs: [AI agent standard](standards/ai-agents.md), [kill switch runbook](runbooks/ai-kill-switch.md).

## 5. Brownfield migration

Existing accounts, subscriptions and projects come in through a transitional area, with detective controls only, until they meet the guardrails and move.

```mermaid
flowchart LR
    E["Existing estate<br/>accounts, subscriptions, projects"] -->|"migration wave file<br/>requests/migrations/"| T["Transitional area<br/>detective controls only,<br/>dry-run policies"]
    T --> R{"Readiness checks<br/>long-lived keys (GR-09), public IPs,<br/>untagged resources, regions"}
    R -->|"blockers"| F["Team fixes, finding by finding"] --> R
    R -->|"clear"| M["Move into its environment area<br/>full guardrails apply"]
    M --> V["Managed like any vended workload"]
```

Specs: the 60-transitional layer in each cloud and [decision records](decisions/README.md).

## Low-level design, per cloud

For reviewers and SREs: the network (hub and spoke, inspection path, address plan, DNS, private endpoints and hybrid links) and identity and deploy trust (Entra ID to roles, the pipeline's OIDC path, break-glass) for each cloud, drawn from the modules and layers that build them.

| Cloud | Network | Identity and deploy trust |
| --- | --- | --- |
| AWS | [aws-network.svg](images/aws-network.svg) | [aws-identity.svg](images/aws-identity.svg) |
| Azure | [azure-network.svg](images/azure-network.svg) | [azure-identity.svg](images/azure-identity.svg) |
| Google Cloud | [gcp-network.svg](images/gcp-network.svg) | [gcp-identity.svg](images/gcp-identity.svg) |

Each cloud's [platform README](../platform/) shows its layer diagram and links these two.
