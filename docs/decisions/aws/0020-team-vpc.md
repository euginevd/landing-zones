# 0020. Team VPCs from the request form

- Status: accepted
- Date: 2026-12-19
- Area: AWS
- Supersedes: the "tenant network patterns" part of [0030](../0030-parked.md)

## Decision

A request can ask for a private network with an optional `network` block, off by default:

| Field | Values | What it does |
| --- | --- | --- |
| `vpc` | true, false | Builds a VPC in each of the team's accounts, from the IPAM pool for its region and segment |
| `internet` | none | No internet gateway, NAT or default route |
| `onPrem` | true, false | Routes to the on-premises ranges through the hub |

The VPC is built by `modules/aws/team-vpc` in the team's own account, attached to the prod or nonprod Cloud WAN segment. Critical workloads get three availability zones and the rest get two. S3 and DynamoDB get gateway endpoints. Other AWS services are reached through the hub's shared interface endpoints, which resolve through its Route 53 Profile.

It's built for AWS first. Placement refuses the option on another cloud, and for Sandbox, which has no segment.

## Why

AI agents need private subnets to run in, and teams aren't allowed to build their own networks. A few fixed choices keep every VPC inside the IP plan and behind the same inspection, which a free-form network setting wouldn't.

A VPC per account was chosen over subnets in one shared VPC. Each team's network stays in its own account, with its own limits, cost and blast radius, and Cloud WAN already does the joining up.

The shared interface endpoints save every team from paying for its own set.

## What follows from it

- IPAM pools match on a `segment` tag, not `environment`, because dev and test share the nonprod pool.
- The core network is shared with the workload OUs. AWS only allows that share from us-east-1 ([Cloud WAN guide](https://docs.aws.amazon.com/network-manager/latest/cloudwan/cloudwan-share-network.html)).
- The network team accepts each prod attachment. A team can ask to join prod but can't let itself in.
- Internet access stays a separate decision. `none` is the only value until there's a need for more.
