# Keys and secrets standard

## Keys

| Data class | Key | Rotation |
| --- | --- | --- |
| `public`, `internal` | Customer-managed key per account (KMS, Key Vault, Cloud KMS) | Yearly, automatic. Every 90 days on Google Cloud, as Google advises |
| `confidential` | Customer-managed key per account and data store | Yearly, automatic. Every 90 days on Google Cloud |
| `restricted` | Group-held key in Thales HSMs through the external key store (KMS XKS, Managed HSM BYOK, Cloud EKM) | Yearly, through CipherTrust Manager |

Root keys live in Thales Luna HSMs in the Sydney and Melbourne data centres. Revoking a group-held key blocks access to the data. Each company in the group has its own area and keys, so one can be cut off without touching the others ([decision 0069](../decisions/0069-company-keys.md)).

## Evidence signing keys

Incident evidence is signed at collection and at every hand-off with an HSM-backed ECDSA P-256 key in sec-forensics, so the cloud logs each signer ([incident response](../runbooks/incident-response.md#preserve-evidence)).

- One signing key per cloud: KMS `alias/lz-evidence-custody` (key usage `SIGN_VERIFY`), Key Vault `evidence-custody` (`EC-HSM`, sign and verify only), Cloud KMS `evidence-custody` (`ASYMMETRIC_SIGN`, `HSM`).
- Only the forensics group signs. On AWS the key policy denies `kms:Sign` to every other principal; on Azure and Google Cloud the role is granted on the key alone.
- Verification uses the exported public key and needs no cloud access. Keep old key versions while any manifest they signed is retained: AWS and Cloud KMS don't rotate asymmetric keys automatically, and Key Vault's yearly rotation keeps the old versions.
- The keys move to post-quantum signing by the dates in the [crypto transition plan](#crypto-transition-plan). By the end of 2028 a second key, ML-DSA-87 in AWS KMS, signs every new record from all three clouds beside the first one ([decision 0082](../decisions/0082-evidence-signing.md)). It isn't built yet.
- Every read of the evidence stores goes to Sentinel, which alerts when the reader is outside the forensics group.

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
| Incident evidence signing | 2028: two signatures on every new record, the old one and ML-DSA-87 | 2030: every record still kept has a new signature as well, and the old key stops signing |

## Enforcement

- GR-04 requires customer-managed keys; the external key stores are built in each cloud's `40-security`.
- GR-09 refuses stored keys and secrets.
- The evidence signing keys, their key policies and the read alert are tested in each cloud's `40-security` and in `platform/azure/30-logging`; `scripts/custody.py` has its own tests.
- CyberArk runs outside this repo; the landing zone builds its Secrets Hub connector ([decision 0062](../decisions/0062-secrets.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
