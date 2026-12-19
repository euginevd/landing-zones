---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0029. Brownfield

## Context

The bank already runs workloads in the cloud that don't meet the guardrails yet.

## Decision

Transitional area per cloud; guardrails in audit mode, then deny.

Brings the existing estate in without breaking it.

## Consequences

- Existing accounts land in a Transitional area with guardrails in audit mode, then move to deny.
