# azure/backup-vault

A Recovery Services vault and a Data Protection backup vault for one subscription and region, with immutability locked, soft delete always on, geo-redundant storage and cross-region restore to the paired region (Australia East pairs with Australia Southeast). One VM backup policy per tier from `policies/backup/tiers.yaml`; `central = true` keeps the long central retention. Both vaults carry delete locks.

Used for the central vault in infra-management (`40-security`) and for every team subscription at vending. With `subscription_id` set it also assigns one DeployIfNotExists policy per tier, so a VM tagged `backup-tier=tier-critical` is backed up under that tier. Azure Business Continuity Center reads these vaults with no extra setup.
