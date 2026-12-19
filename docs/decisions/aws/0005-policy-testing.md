---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws
---

# 0005. Policy testing

## Context

SCPs and other policies need testing before they reach real accounts.

## Decision

Policy Staging OU in the main org, no separate staging org.

A second org drifts and doubles the cost of security services.

## Consequences

- A Policy Staging OU in the main org.

## Alternatives

- A separate staging org: it drifts and doubles security service costs.
