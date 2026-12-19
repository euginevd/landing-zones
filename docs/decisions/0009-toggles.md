---
status: accepted
date: 2026-12-19
owner: finops
clouds: aws, azure, gcp
---

# 0009. Cost toggles

## Context

Firewalls and NAT gateways are the biggest fixed platform costs, and not every environment needs them.

## Decision

Firewalls and NAT behind per-environment toggles.

Pay for inspection where the risk calls for it, not everywhere.

## Consequences

- Inspection can be turned off where the risk is low, such as sandbox.
- Turning a toggle off is a reviewed change, like any other.
