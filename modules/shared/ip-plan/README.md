# shared/ip-plan

The one IP address plan across on-premises, AWS, Azure and GCP (docs/spec/network.md section 1), with an overlap check. Each cloud's /11 splits into a /13 per region and a /15 per environment. Every cloud's network layer reads it, so the plan lives in one place.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `cloud_blocks` | One /11 per cloud (docs/spec/network.md section 1). | `map(string)` | see `variables.tf` | no |
| `environments` | Per-region split into /15s, in order. | `list(string)` | `["prod", "nonprod", "shared", "sandbox"]` | no |
| `onprem_ranges` | Existing on-premises ranges, kept as they are and owned by the network team. Fictional. | `list(string)` | see `variables.tf` | no |
| `regions` | Region folders, in block order. A fourth /13 per cloud is held in reserve for a new region. | `list(string)` | `["sydney", "melbourne", "singapore"]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `cloud_blocks` | Each cloud's /11. |
| `onprem_ranges` | On-premises ranges, for routes and firewall rules. |
| `overlaps` | Any ranges that overlap. Must be empty. |
| `plan` | cloud => region => { block, environments = { env => cidr } }. |
<!-- END_TF_DOCS -->
