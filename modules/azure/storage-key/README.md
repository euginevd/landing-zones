# storage-key (Azure)

A bank-owned key for one platform storage account (GR-04): private premium Key Vault, HSM-backed key rotated yearly, and the identity that uses it. The account sets `customer_managed_key` from the two outputs.

Used by the log archive (`30-logging`), and the forensics and cost export stores (`40-security`).
