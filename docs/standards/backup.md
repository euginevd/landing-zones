# Backup standard

| Tier (tag `backup`) | Frequency | Local retention | Central copy | Retention in central vault |
| --- | --- | --- | --- | --- |
| `tier-critical` | Hourly and daily | 35 days | Melbourne, daily | 7 years (monthly copies) |
| `tier-important` | Daily | 35 days | Melbourne, daily | 1 year, plus 7 years monthly |
| `tier-standard` | Daily | 14 days | Melbourne, weekly | 90 days |

- Central vaults are immutable: AWS Backup Vault Lock in compliance mode, Azure immutable vaults locked, GCP backup vaults with enforced retention.
- One stolen admin account can't weaken them or restore from them:
  - AWS: tier-critical backups also go to a logically air-gapped vault in Melbourne. Recovery from it, and detaching its approval team, need the multi-party approval team. The team is created by hand in the recovery organisation's management account (IAM Identity Center approvers, us-east-1) and shared through RAM; until then the plan warns.
  - Azure: a Resource Guard in the security subscription protects both central vaults. Turning off soft delete, cutting retention, stopping protection and similar critical operations need an approver with Backup MUA Operator on the guard, through PIM. Backup admins hold no role there.
  - Google Cloud: an IAM deny policy on the vault's project lets only the backup admin group, the deploy service account and break-glass restore, delete backups or change the vault and plans.
- Keys: a multi-region customer-managed key in each cloud.
- Native backup services cover managed services; Commvault covers servers and databases across clouds.
- Restore tests run on the DR test schedule in resilience.md.

## Enforcement

AWS backup policies, Azure Policy for backup, GCP backup plans by label, and the detective control GR-14.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
