# Azure platform

The Azure landing zone, built on Azure Landing Zones (ALZ) with Azure Verified Modules. Owned by the platform team and applied in layer order; teams never change it directly.

<p align="center">
  <img src="../../docs/images/azure-layers.svg" alt="Azure platform layers 00 to 60, each with its main services" width="100%">
</p>

## Layers

| Layer | Builds | State |
| --- | --- | --- |
| [00-bootstrap](00-bootstrap/) | State storage, `id-lz-plan` and `id-lz-deploy` managed identities | One, run once by hand |
| [10-org](10-org/) | ALZ management groups and the `bank-canary` copy | One |
| [20-identity](20-identity/) | PIM roles, break-glass, conditional access, Domain Services | One |
| [30-logging](30-logging/) | Ops and Sentinel workspaces, locked archive | One |
| [40-security](40-security/) | ALZ policy, guardrails, Defender for Cloud, backup, Managed HSM | One |
| [50-network](50-network/) | Virtual WAN hubs, firewall, ExpressRoute, Front Door, AI gateway | Per region |
| [60-transitional](60-transitional/) | Existing subscriptions, moved to Corp or Online once they pass the check | One |

Each layer reads the ones below it from remote state and never writes to them ([decision 0007](../../docs/decisions/0007-layers.md)). Every layer README has the same sections: what it builds, state and regions, steps done by hand, and when it's done.

[`lib/`](lib/) holds the bank's ALZ library, layered on the Azure Landing Zones Library.

## Low-level design

<p align="center">
  <img src="../../docs/images/azure-network.svg" alt="Azure network: on-premises, hybrid links, the regional hub with its inspection point, team spokes, the public edge and the address plan" width="100%">
</p>

<p align="center">
  <img src="../../docs/images/azure-identity.svg" alt="Azure identity and deploy trust: people through Entra ID and PIM, the pipeline through GitHub OIDC, and break-glass with its alert" width="100%">
</p>

Sources: [azure-network.drawio](../../docs/images/azure-network.drawio), [azure-identity.drawio](../../docs/images/azure-identity.drawio).

## Regions

Australia East (Sydney), Australia Southeast (Melbourne) and Southeast Asia (Singapore). Sydney applies first in the per-region layers and creates the global pieces; the other two read them from Sydney's state.

## Read next

- Spec: [docs/spec/azure.md](../../docs/spec/azure.md)
- Guardrails: [policies/guardrails/azure](../../policies/guardrails/azure/)
- Decisions: [docs/decisions/azure](../../docs/decisions/azure/)
- Modules: [modules/azure](../../modules/azure/)
