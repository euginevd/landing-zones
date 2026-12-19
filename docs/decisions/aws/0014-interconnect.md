---
status: accepted
date: 2026-12-19
owner: network team
clouds: aws
---

# 0014. Interconnect in code

## Context

Decision aws/0009 picked AWS Interconnect - multicloud, but AWS provider 6.75.0 has no resource for it.

## Decision

The Direct Connect gateway it attaches to, and the hybrid segment it lands in, are in code. The interconnect itself is ordered outside Terraform until the AWS provider has a resource for it. IPsec VPN covers region pairs it doesn't offer (assumed: Singapore).

AWS provider 6.75.0 has no resource for AWS Interconnect - multicloud.

## Consequences

- The interconnect is ordered by hand until the provider supports it.
