# 0008. Ingress

**Status:** Accepted, 19 December 2026

## Context

Apps need public entry points without public endpoints in team subscriptions.

## Decision

Front Door Premium with WAF and Private Link origins.

## Rationale

No public endpoints in team subscriptions, like CloudFront in AWS.

## Implications

- Team subscriptions have no public endpoints.
