---
status: accepted
date: 2026-12-19
owner: network team
clouds: azure
---

# 0008. Ingress

## Context

Apps need public entry points without public endpoints in team subscriptions.

## Decision

Front Door Premium with WAF and Private Link origins.

No public endpoints in team subscriptions, like CloudFront in AWS.

## Consequences

- Team subscriptions have no public endpoints.
