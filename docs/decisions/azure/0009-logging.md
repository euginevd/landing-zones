---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: azure
---

# 0009. Logging

## Context

Operations and security logs have different owners.

## Decision

One operations workspace in Management, a Sentinel workspace in Security.

Follows ALZ, and keeps security data under the security team.

## Consequences

- Security data stays under the security team.
- Operations logs follow the standard ALZ layout.
