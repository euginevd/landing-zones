# 0027. Inspect inside a segment

**Status:** Accepted, 19 December 2026

## Context

Cloud WAN segments split prod from nonprod. Inside a segment, any account's VPC could route straight to any other, with only security groups in the way. Different companies share the prod segment, so one could reach another's network without passing the firewall.

## Decision

`isolate-attachments` is on for prod and nonprod, and each segment is in its own `send-via` list. Traffic between two accounts in the same segment now goes through the inspection VPC, where the firewall drops anything no rule allows.

Azure and Google Cloud already work this way. Virtual WAN routing intent sends private traffic through the hub firewall, and Google Cloud's org firewall policy inspects all egress, including traffic to other teams in the same Shared VPC. Tests now hold all three to it.

## Rationale

The segment names itself rather than using `"*"`, because `"*"` would also connect prod to nonprod.

## Alternatives

- A segment per company: a cleaner map, but companies times environments soon makes a lot of segments, and the shared services need a path to each.
- Security groups only: no central log, and each team would have to get its own rules right.

Sources: [service insertion](https://docs.aws.amazon.com/network-manager/latest/cloudwan/cloudwan-policy-service-insertion.html) and the [AWS Cloud WAN blueprints](https://github.com/aws-samples/aws-cloud-wan-blueprints/blob/main/policy/5-service_insertion.md).

## Implications

- An app that calls another app needs a firewall rule, even inside one company.
- The shared endpoints VPC is on an inspected path too. The hub firewall passes 443 from the region's prod and nonprod ranges to it, and nothing else.
- On-premises reaches an app on 443 only if its request asks ([aws/0034](0034-on-premises-to-apps.md)).
- More traffic is inspected, so firewall cost goes up. Heavy pairs in one company can still use VPC peering by approval.
- Rollback: turn isolation off and take the segment out of its own list, in the same change. AWS refuses a policy that inspects inside a segment without isolation.
