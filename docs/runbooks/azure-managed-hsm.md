# Azure Managed HSM and Thales BYOK

| | |
| --- | --- |
| Use when | First deploying `40-security`, or importing a restricted-data key from the group's Thales HSMs |
| Who | Three key custodians from the HSM admin group, with security architecture present. Two-person control throughout |

## Steps

1. After `40-security` creates `hsm-lz-restricted-syd`, each custodian generates an RSA key pair offline, and they download the security domain with a quorum of 2 of 3. The security domain file and private keys go to the group's safe, never to Azure or this repo.
2. Set `hsm_activated = true` in a pull request. The pipeline then creates one key exchange key per company, `kek-<company>`.
3. Name the key `<company>-<app>-<env>`. On the Thales HSM, wrap the target key with its own company's KEK public key using the Azure BYOK tool. Import the BYOK file with `az keyvault key import --hsm-name ... --byok-file ...`.
4. In the workload's code, grant its managed identity Managed HSM Crypto Service Encryption User on that key only (local RBAC).
5. Grant that company's custodian group Managed HSM Crypto User on its own keys only (scope `/keys/<key-name>`), so it can disable them and no one else's.
6. Record the key name, version and custodians in the key register. Rotation follows the [keys and secrets standard](../standards/keys-and-secrets.md).

## Cut off one company

Its custodians disable that company's keys. Everything encrypted with them stops working within the service's key cache time; the other companies' keys aren't touched.

## Verify

The key shows in the Managed HSM with the imported origin, and the workload can wrap and unwrap with it.
