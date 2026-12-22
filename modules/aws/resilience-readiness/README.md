# aws/resilience-readiness

Readiness checks between DR tests for critical and important workloads ([resilience standard](../../../docs/standards/resilience.md)). Standard workloads get nothing.

- **Resilience Hub:** a policy with the tier's approach, RTO, RPO, backup interval and availability target, and a service that finds the workload's resources by their `app-code` tag. Resilience Hub assesses the service against the policy. Created once per account (`register`, the primary region folder).
- **Detective check:** AWS Config managed rules (`<TYPE>_LAST_BACKUP_RECOVERY_POINT_CREATED`) for EC2, EBS, RDS, Aurora, DynamoDB, EFS and S3. Each rule checks resources tagged `backup = <tier>` and is NON_COMPLIANT when the last recovery point is older than one backup interval plus an hour: 2 hours for critical (checked hourly), 25 hours for important (every six hours). Config rule results reach Security Hub CSPM through its built-in AWS Config integration and are aggregated in sec-security-tooling.

Resilience Hub sends only CloudTrail API events to EventBridge, so there is no event for a failed assessment. Its findings stay in the console, and the Config rules are the alerting part.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `app_code` | App code: Resilience Hub finds the workload's resources by their app-code tag. | `string` | n/a | yes |
| `name` | Workload account name, app-env. | `string` | n/a | yes |
| `region` | AWS region these Config rules run in. | `string` | n/a | yes |
| `regions` | Every AWS region the workload runs in, primary first. | `list(string)` | n/a | yes |
| `tier` | Backup tier: tier-critical, tier-important or tier-standard. Only critical and important are checked. | `string` | n/a | yes |
| `register` | True in the primary region folder: registers the workload with Resilience Hub once per account. | `bool` | `true` | no |
| `tags` | Mandatory tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `enabled` | True when the tier is checked: critical and important. |
| `recovery_point_rules` | Config rule name => managed rule and its parameters. |
| `resilience_hub` | Resilience Hub registration: service, regions, policy targets and the tag it finds resources by (null when not registered here). |
<!-- END_TF_DOCS -->
