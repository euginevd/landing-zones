# azure/backup-vault

A Recovery Services vault and a Data Protection backup vault for one subscription and region, with immutability locked, soft delete always on, geo-redundant storage and cross-region restore to the paired region (Australia East pairs with Australia Southeast). One VM backup policy per tier from `policies/backup/tiers.yaml`; `central = true` keeps the long central retention. Both vaults carry delete locks.

Used for the central vault in infra-management (`40-security`) and for every team subscription at vending. With `subscription_id` set it also assigns one DeployIfNotExists policy per tier, so a VM tagged `backup-tier=tier-critical` is backed up under that tier. Azure Business Continuity Center reads these vaults with no extra setup.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `location` | Vault region; restores also work in the paired region. | `string` | n/a | yes |
| `name` | Name stem, for example lz-central-syd or amla-prod-syd. | `string` | n/a | yes |
| `resource_group_name` | Resource group for the vaults. | `string` | n/a | yes |
| `tiers` | Backup tiers from policies/backup/tiers.yaml. | `map(…)` | n/a | yes |
| `central` | Central vault: keeps the long central retention instead of the local one. | `bool` | `false` | no |
| `resource_guard_id` | Resource Guard in another subscription; its approvers must agree before soft delete, immutability or retention is weakened. Null for none. | `string` | `null` | no |
| `subscription_id` | Subscription to assign the tag-based backup policies in. Null to skip (the central vault). | `string` | `null` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `backup_vault_id` | Data Protection backup vault ID. |
| `policy_ids` | VM backup policy ID by tier, for the tag-based policy assignments. |
| `protection` | Settings the tests check. |
| `recovery_vault_id` | Recovery Services vault ID. |
| `tag_policies` | Tag-based backup assignments by tier (empty for the central vault). |
<!-- END_TF_DOCS -->
