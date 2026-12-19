# gcp/backup

Google Backup and DR Service for a project (docs/spec/gcp.md section 8). The vault sits in Melbourne, so backups survive a Sydney outage and restore there; its minimum enforced retention locks on `enforced_from` and can then only be raised, so backups can't be deleted early. One backup plan per tier from `policies/backup/tiers.yaml`, and each resource labelled `backup-tier` is attached to its tier's plan. Commvault covers servers and databases across clouds (docs/spec/tooling.md).

Assumes Backup and DR's cross-region vaults for Compute Engine, with the plan in the resource's region and the vault in Melbourne.
