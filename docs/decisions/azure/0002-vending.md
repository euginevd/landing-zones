---
status: accepted
date: 2026-12-19
owner: platform team
clouds: azure
---

# 0002. Vending

## Context

Azure needs subscription vending on the same request flow as AWS.

## Decision

Microsoft’s subscription vending module, run by GitHub Actions.

Microsoft-supported, and the same request-to-subscription flow as AWS.

## Consequences

- Subscriptions are created by the same request-to-pull-request flow as AWS accounts.
