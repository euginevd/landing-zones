# 0010. Identity

**Status:** Accepted, 19 December 2026

## Context

AWS access needs a home outside the management account.

## Decision

IAM Identity Center and Managed Microsoft AD in infra-identity.

## Rationale

Keeps the management account clean, with all identity in one place.

## Implications

- The management account holds no identity resources.
- Identity Center is replicated to Melbourne.
