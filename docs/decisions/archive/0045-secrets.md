# 0045. Secrets

**Status:** Superseded by [0062](../0062-secrets.md). Decided 19 December 2026

## Context

Secrets are spread across clouds and on-premises, and stored credentials leak.

## Decision

HashiCorp Vault Enterprise across clouds and on-premises.

## Rationale

One place for secrets, with short-lived credentials instead of stored ones.

## Implications

- Secrets never go in the repo or in Terraform state.
- Apps get short-lived credentials where the target supports it.
