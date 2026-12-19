# 0014. AWS Interconnect - multicloud in code

- Status: accepted
- Date: 2026-12-19
- Area: AWS

## Decision

The Direct Connect gateway it attaches to, and the hybrid segment it lands in, are in code. The interconnect itself is ordered outside Terraform until the AWS provider has a resource for it. IPsec VPN covers region pairs it doesn't offer (assumed: Singapore).

## Why

AWS provider 6.75.0 has no resource for AWS Interconnect - multicloud.
