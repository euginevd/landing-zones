# 0002. Vending

**Status:** Accepted, 19 December 2026

## Context

Azure needs subscription vending on the same request flow as AWS.

## Decision

Microsoft’s subscription vending module, run by GitHub Actions.

## Rationale

Microsoft-supported, and the same request-to-subscription flow as AWS.

## Implications

- Subscriptions are created by the same request-to-pull-request flow as AWS accounts.
