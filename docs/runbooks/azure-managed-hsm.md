# Managed HSM activation and Thales BYOK (Azure)

**Use when:** first deploying `40-security`, or importing a restricted-data key from the bank's Thales HSMs.
**Who:** three key custodians from the HSM admin group, with security architecture present. Two-person control throughout.

1. After `40-security` creates `hsm-lz-restricted-syd`, the custodians each generate an RSA key pair offline and download the security domain with a quorum of 2 of 3. The security domain file and the private keys go to the bank's safe; none are stored in Azure or this repo.
2. Set `hsm_activated = true` in a pull request. The pipeline then creates `kek-thales-byok`, the key exchange key.
3. On the Thales HSM, wrap the target key with the KEK's public key using the Azure BYOK tool, then import the BYOK file into the Managed HSM with `az keyvault key import --hsm-name ... --byok-file ...`.
4. Grant the workload's managed identity Managed HSM Crypto Service Encryption User on that key only (local RBAC), in the workload's code.
5. Record the key name, version and custodians in the key register. Rotation follows docs/standards/keys-and-secrets.md.
