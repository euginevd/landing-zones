---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: azure
---

# 0004. Policy testing

## Context

Azure Policy changes need testing before they reach real subscriptions.

## Decision

Canary copy of the hierarchy in the same tenant.

Microsoft’s recommended way to test policy before it reaches real subscriptions.

## Consequences

- Policy changes are tried on the canary before they reach real subscriptions.
