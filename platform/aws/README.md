# AWS platform

The AWS landing zone, built on Control Tower and AWS Organizations, following the AWS Security Reference Architecture. Owned by the platform team and applied in layer order; teams never change it directly.

<p align="center">
  <img src="../../docs/images/aws-layers.svg" alt="AWS platform layers 00 to 60, each with its main services" width="100%">
</p>

## Layers

| Layer | Builds | State |
| --- | --- | --- |
| [00-bootstrap](00-bootstrap/) | Organisation, Control Tower 4.0, state bucket, `lz-plan` and `lz-deploy` roles | One, run once by hand |
| [10-org](10-org/) | OUs, platform accounts, delegated admins, cost tracking | One |
| [20-identity](20-identity/) | IAM Identity Center with Entra ID, permission sets, root access, break-glass | One |
| [30-logging](30-logging/) | Log archive with Object Lock, Security Lake | Per region |
| [40-security](40-security/) | SCPs and RCPs, Security Hub, GuardDuty, backup vaults, Bedrock guardrail | One |
| [50-network](50-network/) | IPAM, Cloud WAN, inspection, Direct Connect, Firewall Manager | Per region |
| [60-transitional](60-transitional/) | Existing accounts, moved to Workloads once they pass the check | One |

Each layer reads the ones below it from remote state and never writes to them ([decision 0007](../../docs/decisions/0007-layers.md)). Every layer README has the same sections: what it builds, state and regions, steps done by hand, and when it's done.

## Low-level design

<p align="center">
  <img src="../../docs/images/aws-network.svg" alt="AWS network: on-premises, hybrid links, the regional hub with its inspection point, team spokes, the public edge and the address plan" width="100%">
</p>

<p align="center">
  <img src="../../docs/images/aws-identity.svg" alt="AWS identity and deploy trust: people through Entra ID and PIM, the pipeline through GitHub OIDC, and break-glass with its alert" width="100%">
</p>

Sources: [aws-network.drawio](../../docs/images/aws-network.drawio), [aws-identity.drawio](../../docs/images/aws-identity.drawio).

## Regions

Sydney (ap-southeast-2), Melbourne (ap-southeast-4) and Singapore (ap-southeast-1). Sydney applies first in the per-region layers and creates the global pieces; the other two read them from Sydney's state.

## Read next

- Spec: [docs/spec/aws.md](../../docs/spec/aws.md)
- Guardrails: [policies/guardrails/aws](../../policies/guardrails/aws/)
- Decisions: [docs/decisions/aws](../../docs/decisions/aws/)
- Modules: [modules/aws](../../modules/aws/)
