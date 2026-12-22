# gcp/platform-config

Shared GCP values for every layer: the fictional organisation, Cloud Identity customer, billing account and project IDs, regions, folders, environments, network ranges from `modules/shared/ip-plan`, and the state bucket. Replace the fictional IDs when adopting (docs/guides/production.md).

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `github_repository` | The platform repo, owner/name. | `string` | `"euginevd/landing-zones"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `billing_account` | Billing account ID. |
| `customer_id` | Cloud Identity customer ID. |
| `dns_inbound` | Cloud DNS inbound forwarder IPs by region. |
| `domain` | The group's domain, the only one allowed in IAM. |
| `environments` | Environment => folder key and Shared VPC host project key. |
| `folders` | Folder key => display name. |
| `github_repository` | The platform repo. |
| `ip_plan` | GCP's block of the IP plan by region. |
| `networks` | Region => hub, DNS, PSC, AI and per-environment ranges. |
| `onprem_ranges` | On-premises ranges. |
| `org_id` | Organisation ID. |
| `prefix` | Project ID prefix. |
| `project_ids` | Platform project IDs by key. |
| `projects` | Platform projects: key => name and folder key. |
| `regions` | Region folder => location, code and pair. |
| `state` | gcs backend settings; add prefix per folder. |
<!-- END_TF_DOCS -->
