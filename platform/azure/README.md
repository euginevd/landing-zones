# Azure platform

The Azure landing zone, built on Azure Landing Zones (ALZ) with Azure Verified Modules. Owned by the platform team and applied in layer order; teams never change it directly.

## Layers

| Layer | Builds | State |
| --- | --- | --- |
| [00-bootstrap](00-bootstrap/) | State storage, `id-lz-plan` and `id-lz-deploy` managed identities (no Owner; decision azure/0020), and the platform admin Owner grant | One, run once by hand |
| [10-org](10-org/) | ALZ management groups and the `reef-canary` copy | One |
| [20-identity](20-identity/) | PIM roles, break-glass, conditional access, Domain Services | One |
| [30-logging](30-logging/) | Ops and Sentinel workspaces, locked archive | One |
| [40-security](40-security/) | ALZ policy, guardrails, Defender for Cloud, backup, Managed HSM | One |
| [50-network](50-network/) | Virtual WAN hubs, firewall, ExpressRoute, Front Door, AI gateway | Per region |
| [60-transitional](60-transitional/) | Existing subscriptions, moved to Corp or Online once they pass the check | One |

Each layer reads the ones below it from remote state and never writes to them ([decision 0007](../../docs/decisions/0007-layers.md)). Every layer README has the same sections: what it builds, state and regions, steps done by hand, and when it's done.

[`lib/`](lib/) holds the group's ALZ library, layered on the Azure Landing Zones Library.

## Low-level design

<p align="center">
  <img src="../../docs/images/network.svg" alt="Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints" width="100%">
</p>

<p align="center">
  <img src="../../docs/images/identity.svg" alt="Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert" width="100%">
</p>

## Regions

Australia East (Sydney), Australia Southeast (Melbourne) and Southeast Asia (Singapore). Sydney applies first in the per-region layers and creates the global pieces; the other two read them from Sydney's state.

## Read next

- Spec: [docs/spec/azure.md](../../docs/spec/azure.md)
- Guardrails: [policies/guardrails/azure](../../policies/guardrails/azure/)
- Decisions: [docs/decisions/azure](../../docs/decisions/azure/)
- Modules: [modules/azure](../../modules/azure/)
