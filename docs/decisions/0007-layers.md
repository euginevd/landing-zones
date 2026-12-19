---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0007. Layers

## Context

A landing zone is built in a fixed order: you can't attach a network to an organisation that doesn't exist yet. One big Terraform state for everything would be slow to plan and risky to change. A small mistake in a firewall rule could also touch the org structure.

## Decision

Each cloud's platform is split into seven numbered layers under `platform/<cloud>/`. Each layer is its own Terraform state, and they apply in number order.

| Layer | Owns | Can read |
| --- | --- | --- |
| 00-bootstrap | State storage, pipeline identities, OIDC trust | Nothing (run once by hand) |
| 10-org | OUs, management groups or folders, platform accounts | 00 |
| 20-identity | Entra ID federation, access groups, permission sets | 00, 10 |
| 30-logging | Central logs and the security data lake, per region | 00, 10, 20 |
| 40-security | Guardrails, security services, backup | 00 to 30 |
| 50-network | IP plan, core network, inspection, ingress, hybrid links, per region | 00 to 40 |
| 60-transitional | Brownfield intake for existing accounts | 00 to 50 |

```
00 bootstrap → 10 org → 20 identity → 30 logging → 40 security → 50 network → 60 transitional
                                                                          ↓
                                                               tenants (read only)
```

A layer reads earlier layers' outputs and never writes to them. Regional layers (30 and 50) have a folder per region. In 50-network, Sydney goes first because it creates the global pieces. Tenants sit outside the layers and only read platform outputs. The numbers are the same in AWS, Azure and GCP.

## Consequences

- A change only touches one layer's state, so a network change can't break the org.
- Building from scratch is a walk from 00 to 60. Nothing has to be applied twice to fill in IDs.
- A layer can't depend on a later one. When it needs to (Azure policy needs workspace IDs), the work is split across layers, as in azure/0012.
- The gaps in the numbering leave room for a new layer without renumbering.
- Seven states per cloud plus regional folders means more pipeline runs. `scripts/check.sh --changed` keeps that to what's affected.

## Alternatives

- One state per cloud: simple, but slow plans and a big blast radius.
- Layers named without numbers: the apply order would live only in the docs.
