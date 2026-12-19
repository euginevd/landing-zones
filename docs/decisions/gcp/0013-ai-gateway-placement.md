# 0013. AI gateway in the Sydney network layer; some AI controls by hand

- Status: accepted
- Date: 2026-12-19
- Area: GCP

## Decision

The Apigee AI gateway, Model Armor and Agent Gateway are built by `platform/gcp/50-network/sydney` into `infra-ai-platform`, with instances in Sydney and Melbourne. They need the hub VPC, its PSC endpoints and the internal DNS zone, which that layer owns. The customer data perimeter lives in 40-security; vending adds confidential and restricted projects to it.

Done by hand and recorded: switching on Security Command Center's AI protection (an Enterprise tier setting with no Terraform resource), and registering approved agent templates in Agent Registry once the security team signs them off.

## Why

Same placement as the Azure gateway (decision azure/0015), so both clouds put shared AI plumbing next to the network it depends on.
