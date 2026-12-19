---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0051. Code security

## Context

Every repo needs secret, dependency and code scanning.

## Decision

GitHub Advanced Security on every repo.

Built into GitHub, which the bank already uses.

## Consequences

- Secret, dependency and code scanning run on every pull request.
- Findings stay in GitHub, next to the code.
