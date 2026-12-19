---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0045. Secrets

## Context

Secrets are spread across clouds and on-premises, and stored credentials leak.

## Decision

HashiCorp Vault Enterprise across clouds and on-premises.

One place for secrets, with short-lived credentials instead of stored ones.

## Consequences

- Secrets never go in the repo or in Terraform state.
- Apps get short-lived credentials where the target supports it.
