# azure/storage-key

A group-owned key for one platform storage account (GR-04): private premium Key Vault, HSM-backed key rotated yearly, and the identity that uses it. The account sets `customer_managed_key` from the two outputs.

Used by the log archive (`30-logging`), and the forensics and cost export stores (`40-security`).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `location` | Azure region. | `string` | n/a | yes |
| `name` | Short name of the store, used as kv-lz-<name>-<region> and id-lz-<name>-cmk. | `string` | n/a | yes |
| `resource_group_name` | Resource group the storage account sits in. | `string` | n/a | yes |
| `tags` | Tags. | `map(string)` | n/a | yes |
| `tenant_id` | Entra tenant ID. | `string` | n/a | yes |
| `region_code` | Region code, such as syd. | `string` | `"syd"` | no |
| `setup_ips` | Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `identity_id` | Identity the storage account uses to reach the key. |
| `key_id` | Versionless key ID, so the account follows each rotation. |
| `key_vault_id` | Vault holding the key, for its private endpoint. |
<!-- END_TF_DOCS -->
