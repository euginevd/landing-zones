# 0033. Key custody

**Status:** Accepted, 19 December 2026

## Context

The group must hold the keys to its most sensitive data, but hardware keys for everything would cost too much.

## Decision

Customer-managed keys per account by default; restricted data on group-held keys in Thales HSMs; secrets in CyberArk ([0062](0062-secrets.md)), never in the repo (docs/spec/tooling.md).

## Rationale

The group holds the keys to its most sensitive data, without the cost of hardware modules for everything.

## Implications

- Customer-managed keys per account by default.
- Restricted data uses group-held keys in Thales HSMs.
- Secrets live in CyberArk, never in the repo.
