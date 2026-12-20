# 0033. Key custody

## Context

The bank must hold the keys to its most sensitive data, but hardware keys for everything would cost too much.

## Decision

Customer-managed keys per account by default; restricted data on bank-held keys in Thales HSMs; secrets in CyberArk ([0062](0062-secrets.md)), never in the repo (docs/spec/tooling.md).

The bank holds the keys to its most sensitive data, without the cost of hardware modules for everything.

## Consequences

- Customer-managed keys per account by default.
- Restricted data uses bank-held keys in Thales HSMs.
- Secrets live in CyberArk, never in the repo.
