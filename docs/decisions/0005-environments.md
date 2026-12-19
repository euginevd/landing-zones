# 0005. Environments

## Context

Teams need somewhere to experiment safely and a controlled path to production.

## Decision

Sandbox, dev, test and prod.

Sandbox for safe experiments with no customer data; prod gated by a second reviewer.

## Consequences

- Sandbox holds no customer data.
- Prod changes need a second reviewer.
