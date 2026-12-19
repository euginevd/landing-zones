# 0033. Key custody

- Status: accepted
- Date: 2026-12-19
- Area: Governance

## Decision

Customer-managed keys per account by default; restricted data on bank-held keys in Thales HSMs; secrets in HashiCorp Vault, never in the repo (see the Tooling tab)

## Why

The bank holds the keys to its most sensitive data, without the cost of hardware modules for everything
