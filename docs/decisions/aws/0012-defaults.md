---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws
---

# 0012. Account defaults

## Context

New accounts come with defaults, such as a default VPC, that the bank doesn't want.

## Decision

Declarative policies at the root; default VPCs deleted at vending.

Every new account starts locked down.

## Consequences

- Every new account starts locked down, with no default VPC.
