# aws/break-glass

Two emergency IAM users in the management account, independent of Entra, and a `lz-break-glass` role in every member account (deployed by a service-managed StackSet) that only those users can assume, with MFA. Every sign-in and every assume raises an alarm. No access keys exist, and the users can do nothing without MFA.

By hand: each user gets two FIDO2 security keys, registered by an IAM admin in the console (AWS only allows passkeys and security keys to be enabled in the console, not through the API or Terraform). Passwords are set by hand and sealed, split in two, in the break-glass safes with the keys, never in the PAM vault. The [break-glass runbook](../../../docs/runbooks/break-glass.md) has the steps.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `alert_email` | Security team address for break-glass alarms. | `string` | n/a | yes |
| `regions` | Regions the alarm rule is deployed to in each account. | `list(string)` | n/a | yes |
| `security_account_id` | Account that receives break-glass events (sec-security-tooling). | `string` | n/a | yes |
| `target_ou_ids` | OUs the break-glass role is deployed to (normally the root). | `list(string)` | n/a | yes |
| `max_session_seconds` | Break-glass session length. | `number` | `3600` | no |
| `role_name` | Name of the break-glass role deployed in every member account. | `string` | `"lz-break-glass"` | no |
| `user_names` | The two emergency IAM users in the management account. Passwords and FIDO2 keys are set by hand and kept in the break-glass safes (docs/runbooks/break-glass.md). | `list(string)` | `["breakglass-1", "breakglass-2"]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `alarm_topic_arn` | SNS topic for break-glass sign-in alarms. |
| `assume_event_pattern` | EventBridge pattern for break-glass role use, for the central alarm in sec-security-tooling. |
| `role_name` | Break-glass role name in every account. SCPs exempt it. |
| `user_arns` | The two break-glass users. |
<!-- END_TF_DOCS -->
