# 0012. Account defaults

**Status:** Accepted, 19 December 2026

## Context

New accounts come with defaults, such as a default VPC, that the group doesn't want.

## Decision

Declarative policies at the root; default VPCs deleted at vending.

## Rationale

Every new account starts locked down.

## Implications

- Every new account starts locked down, with no default VPC.
