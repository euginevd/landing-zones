# 0008. Ingress

**Status:** Accepted, 19 December 2026

## Context

Apps need public entry points without public subnets in team accounts.

## Decision

CloudFront with cross-account VPC origins.

## Rationale

No public subnets in team accounts, with WAF and Shield in one place.

## Implications

- Team accounts have no public subnets.
- WAF and Shield are managed in one place.
