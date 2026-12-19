# external-key-store

A KMS external key store (XKS) and key for restricted data, with key material held in the bank's Thales HSMs behind a CipherTrust XKS proxy reached through a VPC endpoint service. The proxy credential is passed in by the pipeline from Secrets Manager and is sensitive in state. Wired into a tenant once the bank's proxy exists; until then restricted accounts use customer-managed KMS keys.
