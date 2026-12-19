# azure/state-backend

Terraform state for Azure: a storage account with versioning, soft delete, a customer-managed HSM key from Key Vault, Entra-only access (no shared keys), a delete lock, and blob lease locking from the azurerm backend.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `key_vault_name` | Key Vault holding the state encryption key. | `string` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `resource_group_name` | Resource group for state. | `string` | n/a | yes |
| `storage_account_name` | Globally unique storage account name. | `string` | n/a | yes |
| `tenant_id` | Entra tenant ID. | `string` | n/a | yes |
| `allowed_subnet_ids` | Runner subnets allowed through the storage firewall. Empty means private endpoint only. | `list(string)` | `[]` | no |
| `retention_days` | Soft delete and version retention for state blobs. | `number` | `90` | no |
| `setup_ips` | Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only. | `list(string)` | `[]` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backend_config` | azurerm backend settings; add key per folder. Locking uses blob leases. |
| `container_id` | State container ID, the scope for pipeline data roles. |
| `key_vault_id` | Vault holding the state key. |
| `protection` | Settings the tests check. |
| `resource_group_id` | State resource group ID. |
| `storage_account_id` | State storage account ID. |
<!-- END_TF_DOCS -->
