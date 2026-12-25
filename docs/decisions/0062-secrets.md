# 0062. Secrets

**Status:** Accepted, 20 December 2026

Supersedes [0045](archive/0045-secrets.md).

## Context

App and pipeline secrets are spread across clouds and on premises, and stored credentials leak. With PAM on CyberArk ([0061](0061-pam.md)), a second vendor for secrets means a second audit trail and a second set of admins.

## Decision

CyberArk for app and pipeline secrets across all three clouds and on premises:

- CyberArk is the source of truth. It holds, rotates and audits every app secret, with a safe per team.
- Secrets Hub syncs each secret into the cloud's own store (Secrets Manager, Key Vault, Secret Manager), so apps read secrets the native way, with no agent.
- Workloads that run outside a cloud, and pipelines, sign in to CyberArk with their own identity (OIDC or a cloud role), never a stored token.

## Rationale

Why CyberArk over HashiCorp Vault ([0045](archive/0045-secrets.md)): one vendor and one audit trail for privileged credentials and app secrets.

## Implications

- Secrets never go in the repo or in Terraform state.
- Apps get short-lived credentials where the target supports it.
- The native secret stores hold copies; changes are made in CyberArk, not in the cloud console.
- The landing zone builds the Secrets Hub connector in each cloud (`policies/tooling/connectors.yaml`).
