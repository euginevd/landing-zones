---
status: accepted
date: 2026-12-19
owner: network team
clouds: aws
---

# 0008. Ingress

## Context

Apps need public entry points without public subnets in team accounts.

## Decision

CloudFront with cross-account VPC origins.

No public subnets in team accounts, with WAF and Shield in one place.

## Consequences

- Team accounts have no public subnets.
- WAF and Shield are managed in one place.
