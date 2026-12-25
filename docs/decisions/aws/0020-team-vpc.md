# 0020. Team VPCs

**Status:** Accepted, 19 December 2026

Supersedes [0030](../0030-parked.md) (tenant network patterns). Partly superseded by [aws/0033](0033-approved-egress.md) (a request can ask for approved destinations).

## Context

AI agents need private subnets, and teams aren't allowed to build their own networks.

## Decision

A request can ask for a private network with an optional `network` block, off by default:

| Field | Values | What it does |
| --- | --- | --- |
| `vpc` | true, false | Builds a VPC in each of the team's accounts, from the IPAM pool for its region and segment |
| `internet` | none | No internet gateway, NAT or default route |
| `onPrem` | true, false | Routes to the on-premises ranges through the hub |

The VPC is built by `modules/aws/team-vpc` in the team's own account, attached to the prod or nonprod Cloud WAN segment. Critical workloads get three availability zones and the rest get two. S3 and DynamoDB get gateway endpoints. Other AWS services are reached through the hub's shared interface endpoints, which resolve through its Route 53 Profile.

It's built for AWS first. Placement refuses the option on another cloud, and for Sandbox, which has no segment.

## Rationale

A few fixed choices keep every VPC inside the IP plan and behind the same inspection, which a free-form network setting wouldn't.

The shared interface endpoints save every team from paying for its own set.

## Alternatives

- Subnets in one shared VPC: a VPC per account keeps each team's limits, cost and blast radius in its own account, and Cloud WAN already does the joining up.

## Implications

- IPAM pools match on a `segment` tag, not `environment`, because dev and test share the nonprod pool.
- The core network is shared with the workload OUs. AWS only allows that share from us-east-1 ([Cloud WAN guide](https://docs.aws.amazon.com/network-manager/latest/cloudwan/cloudwan-share-network.html)).
- The network team accepts each prod attachment. A team can ask to join prod but can't let itself in.
- Internet access stays a separate decision. `none` is the only value until there's a need for more.
