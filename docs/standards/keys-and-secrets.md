# Keys and secrets standard

## Keys

| Data class | Key | Rotation |
| --- | --- | --- |
| `public`, `internal` | Customer-managed key per account (KMS, Key Vault, Cloud KMS) | Yearly, automatic. Every 90 days on Google Cloud, as Google advises |
| `confidential` | Customer-managed key per account and data store | Yearly, automatic. Every 90 days on Google Cloud |
| `restricted` | Group-held key in Thales HSMs through the external key store (KMS XKS, Managed HSM BYOK, Cloud EKM) | Yearly, through CipherTrust Manager |

Root keys live in Thales Luna HSMs in the Sydney and Melbourne data centres. Revoking a group-held key blocks access to the data. Each company in the group has its own area and keys, so one can be cut off without touching the others ([decision 0069](../decisions/0069-company-keys.md)).

## Secrets

- CyberArk is the one place for app secrets, with a safe per team, synced into each cloud's secret store by Secrets Hub (decision 0062).
- Pipelines and workloads sign in with their own identity (OIDC or cloud role), never a stored token.
- Apps read secrets from their cloud's native store; changes are made in CyberArk, not the console.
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
- CyberArk runs outside this repo; the landing zone builds its Secrets Hub connector ([decision 0062](../decisions/0062-secrets.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
