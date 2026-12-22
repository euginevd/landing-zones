# 0012. Account defaults

## Context

New accounts come with defaults, such as a default VPC, that the group doesn't want.

## Decision

Declarative policies at the root; default VPCs deleted at vending.

Every new account starts locked down.

## Consequences

- Every new account starts locked down, with no default VPC.
