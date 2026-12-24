# AWS platform

The AWS landing zone, built on Control Tower and AWS Organizations, following the AWS Security Reference Architecture. Owned by the platform team and applied in layer order; teams never change it directly.

## Layers

| Layer | Builds | State |
| --- | --- | --- |
| [00-bootstrap](00-bootstrap/) | Organisation, Control Tower 4.0, state bucket, `lz-plan` and `lz-deploy` roles | One, run once by hand |
| [10-org](10-org/) | OUs, platform accounts, delegated admins, cost tracking | One |
| [20-identity](20-identity/) | IAM Identity Center with Entra ID, permission sets, root access, break-glass | One |
| [30-logging](30-logging/) | Log archive with Object Lock, Security Lake. Singapore's logs land in Sydney | Per region |
| [40-security](40-security/) | SCPs and RCPs, Security Hub, GuardDuty, backup vaults, Bedrock guardrail | One |
| [50-network](50-network/) | IPAM, Cloud WAN, inspection, Direct Connect, Firewall Manager | Per region |
| [60-transitional](60-transitional/) | Existing accounts, moved to Workloads once they pass the check | One |

Each layer reads the ones below it from remote state and never writes to them ([decision 0007](../../docs/decisions/0007-layers.md)). Every layer README has the same sections: what it builds, state and regions, steps done by hand, and when it's done.

## Low-level design

<p align="center">
  <img src="../../docs/images/network.svg" alt="Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints" width="100%">
</p>

<p align="center">
  <img src="../../docs/images/identity.svg" alt="Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert" width="100%">
</p>

## Regions

Sydney (ap-southeast-2), Melbourne (ap-southeast-4) and Singapore (ap-southeast-1). Sydney applies first in the per-region layers and creates the global pieces; the other two read them from Sydney's state.

## Read next

- Spec: [docs/spec/aws.md](../../docs/spec/aws.md)
- Guardrails: [policies/guardrails/aws](../../policies/guardrails/aws/)
- Decisions: [docs/decisions/aws](../../docs/decisions/aws/)
- Modules: [modules/aws](../../modules/aws/)
