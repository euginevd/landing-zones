---
status: accepted
date: 2026-12-19
owner: identity team
clouds: aws
---

# 0010. Identity

## Context

AWS access needs a home outside the management account.

## Decision

IAM Identity Center and Managed Microsoft AD in infra-identity.

Keeps the management account clean, with all identity in one place.

## Consequences

- The management account holds no identity resources.
- Identity Center is replicated to Melbourne.
