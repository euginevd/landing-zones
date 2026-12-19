---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0028. Standards

## Context

A policy, its standard and the code that enforces it tend to drift when kept apart.

## Decision

Cloud standards in docs/standards/, policy copies in docs/policies/, enforced in policies/

A policy, its standard and the code that enforces it change together, and agents read the same rules as people.

## Consequences

- Standards live in docs/standards/, policy copies in docs/policies/, enforcement in policies/.
- Agents read the same rules as people.
