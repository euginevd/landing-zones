---
type: standard
owner: Security Architecture
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: phase two
---

# Keys and secrets standard

## Keys

| Data class | Key | Rotation |
| --- | --- | --- |
| `public`, `internal` | Customer-managed key per account (KMS, Key Vault, Cloud KMS) | Yearly, automatic |
| `confidential` | Customer-managed key per account and data store | Yearly, automatic |
| `restricted` | Bank-held key in Thales HSMs through the external key store (KMS XKS, Managed HSM BYOK, Cloud EKM) | Yearly, through CipherTrust Manager |

Root keys live in Thales Luna HSMs in the Sydney and Melbourne data centres. Revoking a bank-held key blocks access to the data.

## Secrets

- HashiCorp Vault Enterprise is the one place for app secrets, with a namespace per team.
- Pipelines and workloads sign in with their own identity (OIDC or cloud role), never a stored token.
- Cloud-native secret stores only where a managed service needs one.
- No secret in code, config, variables or state.

## Crypto transition plan

TLS 1.3 everywhere, with hybrid post-quantum key exchange where each cloud supports it. Inventory of algorithms in Venafi and CipherTrust.

| System | Move to post-quantum key exchange | Retire traditional asymmetric signing |
| --- | --- | --- |
| Public edge (CloudFront, Front Door, Cloud Load Balancing) | 2027 | 2029 |
| Internal TLS (Private CA) | 2028 | 2030 |
| Code and image signing | 2028 | 2030 |

## Enforcement

- GR-04 requires customer-managed keys; the external key stores are built in each cloud's `40-security`.
- GR-09 refuses stored keys and secrets.
- Vault runs outside this repo ([decision 0045](../decisions/0045-secrets.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
