---
type: runbook
owner: security engineering (key custodians)
status: current
last-reviewed: 2026-12-19
---

# Azure Managed HSM and Thales BYOK

| | |
| --- | --- |
| Use when | First deploying `40-security`, or importing a restricted-data key from the bank's Thales HSMs |
| Who | Three key custodians from the HSM admin group, with security architecture present. Two-person control throughout |

## Steps

1. After `40-security` creates `hsm-lz-restricted-syd`, each custodian generates an RSA key pair offline, and they download the security domain with a quorum of 2 of 3. The security domain file and private keys go to the bank's safe, never to Azure or this repo.
2. Set `hsm_activated = true` in a pull request. The pipeline then creates `kek-thales-byok`, the key exchange key.
3. On the Thales HSM, wrap the target key with the KEK's public key using the Azure BYOK tool. Import the BYOK file with `az keyvault key import --hsm-name ... --byok-file ...`.
4. In the workload's code, grant its managed identity Managed HSM Crypto Service Encryption User on that key only (local RBAC).
5. Record the key name, version and custodians in the key register. Rotation follows the [keys and secrets standard](../standards/keys-and-secrets.md).

## Verify

The key shows in the Managed HSM with the imported origin, and the workload can wrap and unwrap with it.
