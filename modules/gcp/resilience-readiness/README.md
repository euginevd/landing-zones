# gcp/resilience-readiness

Readiness checks between DR tests for critical and important workloads ([resilience standard](../../../docs/standards/resilience.md)). Standard workloads get nothing.

Google Cloud's readiness view is the Backup and DR console: the vault, a backup plan per tier and the plan associations come from [modules/gcp/backup](../backup/README.md). Backup plans have no RTO setting, and that module backs critical workloads up every 6 hours, the shortest hourly interval it allows, so critical and important RPOs rest on replication, not backups.

- **Detective check:** a log-based Cloud Monitoring alert on failed scheduled backups in the workload's vault job log (`backupdr.googleapis.com/bdr_backup_restore_jobs`, `jobStatus = FAILED`, `jobCategory = SCHEDULED_BACKUP`). It's critical for critical workloads and an error for important ones.
- **Already routed to security:** Security Command Center Event Threat Detection (Enterprise, on at org level) raises Backup and DR findings when a plan or plan association is removed, or a plan's backup frequency or retention is reduced. The platform streams active findings to Sentinel.

The alert notifies only the channels passed in `notification_channels`. Team projects have no security channel yet, so until the platform provides one, incidents show in the project's Cloud Monitoring.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `name` | Workload name, app-env. | `string` | n/a | yes |
| `project_id` | The workload's project, which holds its Backup and DR vault. | `string` | n/a | yes |
| `tier` | Backup tier: tier-critical, tier-important or tier-standard. Only critical and important are checked. | `string` | n/a | yes |
| `labels` | Mandatory labels. | `map(string)` | `{}` | no |
| `notification_channels` | Cloud Monitoring channels in this project that get the alert. Empty: incidents show only in the project's Cloud Monitoring. | `list(string)` | `[]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `enabled` | True when the tier is checked: critical and important. |
| `failed_backup_alert` | Alert on failed scheduled backups: severity, log filter and channels (null for lower tiers). |
<!-- END_TF_DOCS -->
