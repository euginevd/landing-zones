# gcp/backup

Google Backup and DR Service for a project (docs/spec/gcp.md section 8). The vault sits in Melbourne, so backups survive a Sydney outage and restore there; its minimum enforced retention locks on `enforced_from` and can then only be raised, so backups can't be deleted early. One backup plan per tier from `policies/backup/tiers.yaml`, and each resource labelled `backup-tier` is attached to its tier's plan. Commvault covers servers and databases across clouds (docs/spec/tooling.md).

Assumes Backup and DR's cross-region vaults for Compute Engine, with the plan in the resource's region and the vault in Melbourne.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `labels` | Labels. | `map(string)` | n/a | yes |
| `name` | Name prefix. | `string` | n/a | yes |
| `project_id` | Project that holds the vault and plans. | `string` | n/a | yes |
| `tiers` | Tiers from policies/backup/tiers.yaml. | `map(…)` | n/a | yes |
| `enforced_from` | When the vault's minimum retention locks (RFC 3339). After this it can only be raised. | `string` | `"2027-01-01T00:00:00Z"` | no |
| `location` | Region of the protected resources (plans live here). | `string` | `"australia-southeast1"` | no |
| `protected` | Resources labelled backup-tier: name => Compute Engine instance ID (projects/<p>/zones/<z>/instances/<n>) and tier. | `map(…)` | `{}` | no |
| `vault_location` | Where backups are kept: Melbourne, so they restore there. | `string` | `"australia-southeast2"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `plans` | Tier => plan ID. |
| `protected` | Resource => plan it's attached to. |
| `vault` | Vault location and enforced minimum retention. |
<!-- END_TF_DOCS -->
