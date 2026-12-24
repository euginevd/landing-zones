# aws/account-vending

Runs in the management account. Creates a team account in a Control Tower registered OU, so automatic enrolment baselines it on arrival; attaches the GR-08 data residency SCP when the account holds customer data or its class is confidential or restricted; sets a monthly budget with alerts at 80% and 100%, and stops AI calls at 100% when `ai_cap` is set; and sets the security, billing and operations alternate contacts to the team's mailboxes. Decommissioning starts from the `decommission` date: the account moves to Suspended (step 1). After `hold_days` (30) the next run drops the account with `close_on_deletion` on, which closes it (step 4); AWS keeps a closed account recoverable for 90 days. The account ID is held in `terraform_data`, so the rest of the tenant still plans during the closing run. `prevent_destroy` is gone because the close is a planned destroy; the tenant pipeline and `vend.py generate --check` are what stop an accidental one.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `backup_tier` | Backup tier tag for the account (tier-critical, tier-important or tier-standard). | `string` | n/a | yes |
| `budget_emails` | Who gets budget alerts: the team's and the cost centre owner's mailboxes. | `list(string)` | n/a | yes |
| `contacts` | Team mailboxes for AWS security, billing and operations notices, and the phone AWS can call. | `object(…)` | n/a | yes |
| `monthly_budget_usd` | Monthly budget in USD, the currency AWS cost data is kept in. Alerts go out at 80% (forecast and actual) and 100% (actual). | `number` | n/a | yes |
| `name` | Account name, app-env (from shared/naming). | `string` | n/a | yes |
| `ou_id` | OU the account is created in. It must be registered with Control Tower, so the account is enrolled on arrival. | `string` | n/a | yes |
| `suspended_ou_id` | Suspended OU, for decommissioned accounts. | `string` | n/a | yes |
| `tags` | The seven mandatory tags, plus backup. | `map(string)` | n/a | yes |
| `data_residency_policy_id` | GR-08 data residency SCP, attached when the account holds customer data or its class is confidential or restricted. Null to skip. | `string` | `null` | no |
| `ai_cap` | Stops the account's AI calls at 100% of its budget: the kill switch SCP, the role AWS Budgets attaches it with, and whether that happens without approval. Null for none. | `object(…)` | `null` | no |
| `decommission` | Date (YYYY-MM-DD) decommissioning starts, or null. The account moves to Suspended, then closes after the hold. | `string` | `null` | no |
| `email_domain` | Domain for account root emails; each account gets aws+<name>@<domain>, a shared mailbox. | `string` | `"reef.example.com"` | no |
| `hold_days` | Days in Suspended before the account is closed. | `number` | `30` | no |

## Outputs

| Name | Description |
| --- | --- |
| `account_id` | New account ID. |
| `account_name` | Account name. |
| `execution_role_arn` | Role the pipeline assumes for the account's first baseline. |
| `parent_id` | OU the account sits in. |
<!-- END_TF_DOCS -->
