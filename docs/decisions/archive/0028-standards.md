# 0028. Standards

**Status:** Superseded by [0080](../0080-group-policies.md). Decided 19 December 2026

## Context

A policy, its standard and the code that enforces it tend to drift when kept apart.

## Decision

Cloud standards in docs/standards/, policy copies in docs/policies/, enforced in policies/

## Rationale

A policy, its standard and the code that enforces it change together, and agents read the same rules as people.

## Implications

- Standards live in docs/standards/, policy copies in docs/policies/, enforcement in policies/.
- Agents read the same rules as people.
