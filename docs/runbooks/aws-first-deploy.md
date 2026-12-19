---
type: runbook
owner: platform team
status: current
last-reviewed: 2026-12-19
---

# AWS first deploy

| | |
| --- | --- |
| Use when | A bank adopting this repo deploys the AWS layers and first tenants for real |
| Who | The platform team, from the management account |
| Why this order | [Decision 0007: Layers](../decisions/0007-layers.md) |

## Prerequisites

- A sandbox organisation to run it in first.
- The state backend and credentials of the bank's own choosing ([production guide](../guides/production.md)).

## Steps

1. **00-bootstrap**, with a local backend the first time, then migrate state into the bucket it creates. This creates the organisation, Security OU, core accounts and the Control Tower landing zone.
2. Switch on **automatic account enrolment** in the Control Tower console or with `UpdateLandingZone`. The provider has no argument for it (decision aws/0015).
3. **10-org**, **20-identity**, **30-logging** (sydney, then melbourne and singapore), **40-security**.
4. **50-network/sydney** first (it creates IPAM, Cloud WAN, the DX gateway and the delegations), then melbourne and singapore. Order the Direct Connect cross-connects and AWS Interconnect - multicloud separately (decision aws/0014).
5. **60-transitional**.
6. Tenants. The `apply` workflow creates a new tenant's account first, then applies the whole folder. By hand, do the same: `-target=module.account`, then a full apply. Then run `scripts/aws/delete-default-vpcs.sh` with the account's execution role.
7. If a request asked for a VPC, the network team accepts each prod account's Cloud WAN attachment in Network Manager (infra-network). If its routes failed before that, apply again.

## Verify

Each layer plans clean after its apply. A later layer fails to plan until the earlier ones are applied, because it reads them through remote state.
