# 0005. Environments

**Status:** Accepted, 19 December 2026

## Context

Teams need somewhere to experiment safely and a controlled path to production.

## Decision

Sandbox, dev, test and prod.

## Rationale

Sandbox for safe experiments with no customer data; prod gated by a second reviewer.

## Implications

- Sandbox holds no customer data.
- Prod changes need a second reviewer.
