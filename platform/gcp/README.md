# Google Cloud platform

The Google Cloud landing zone, built on Google's enterprise foundations blueprint. Owned by the platform team and applied in layer order; teams never change it directly.

## Layers

| Layer | Builds | State |
| --- | --- | --- |
| [00-bootstrap](00-bootstrap/) | Seed project, state bucket, Workload Identity Federation, `sa-lz-plan` and `sa-lz-deploy` | One, run once by hand |
| [10-org](10-org/) | Folders by environment, platform projects, who can create projects | One |
| [20-identity](20-identity/) | Entra sign-in, Privileged Access Manager, Managed AD | One |
| [30-logging](30-logging/) | Org log sinks, locked bucket, Sentinel feed | One |
| [40-security](40-security/) | Org Policy, IAM deny, SCC, VPC Service Controls, backup | One |
| [50-network](50-network/) | Hub and Shared VPCs, NCC, Cloud NGFW, Interconnect, edge | Per region |
| [60-transitional](60-transitional/) | Existing projects, moved to their environment folder once they pass the check | One |

Each layer reads the ones below it from remote state and never writes to them ([decision 0007](../../docs/decisions/0007-layers.md)). Every layer README has the same sections: what it builds, state and regions, steps done by hand, and when it's done.

## Low-level design

<p align="center">
  <img src="../../docs/images/network.svg" alt="Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints" width="100%">
</p>

<p align="center">
  <img src="../../docs/images/identity.svg" alt="Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert" width="100%">
</p>

## Regions

Sydney (australia-southeast1), Melbourne (australia-southeast2) and Singapore (asia-southeast1). Sydney applies first in the per-region layers and creates the global pieces; the other two read them from Sydney's state.

## Read next

- Spec: [docs/spec/gcp.md](../../docs/spec/gcp.md)
- Guardrails: [policies/guardrails/gcp](../../policies/guardrails/gcp/)
- Decisions: [docs/decisions/gcp](../../docs/decisions/gcp/)
- Modules: [modules/gcp](../../modules/gcp/)
