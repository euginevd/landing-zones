# aws/network-core

Global network pieces in infra-network, created once from Sydney: IPAM with a pool per region and environment (shared to the matching OU through RAM), the Cloud WAN core network and its policy, and the Direct Connect gateway attached to the hybrid segment.

The core network is shared with the workload OUs through RAM, so team accounts can attach their own VPCs. Each pool requires a `segment` tag on any VPC that draws from it.

Segments: prod, nonprod, shared and hybrid. There are no `share` actions, so segments only meet through the inspection function group, and prod and nonprod never meet at all.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `aws_block` | AWS's /11 from the IP plan. | `string` | n/a | yes |
| `environment_ou_arns` | Environment => OU ARN that gets that environment's IPAM pools through RAM. | `map(string)` | n/a | yes |
| `ip_plan` | AWS part of the ip-plan module output: region => { block, environments = { env => cidr } }. | `map(…)` | n/a | yes |
| `network_account_id` | infra-network account ID: IPAM and Network Manager delegated admin. | `string` | n/a | yes |
| `asn_range` | Private ASN range for Cloud WAN edges. | `string` | `"64512-64520"` | no |
| `dx_gateway_asn` | Amazon-side ASN for the Direct Connect gateway. | `number` | `64600` | no |
| `dx_regions` | Regions where Direct Connect lands (short names). | `list(string)` | `["sydney", "melbourne"]` | no |
| `regions` | Governed regions: short name => AWS region. | `map(string)` | see `variables.tf` | no |

## Outputs

| Name | Description |
| --- | --- |
| `core_network_arn` | Cloud WAN core network ARN. |
| `core_network_id` | Cloud WAN core network ID. |
| `core_network_policy` | The core network policy, decoded, for tests and review. |
| `dx_gateway_id` | Direct Connect gateway ID. |
| `env_pool_cidrs` | \"<region>-<environment>\" => CIDR. |
| `env_pool_ids` | \"<region>-<environment>\" => IPAM pool ID. |
| `global_network_id` | Network Manager global network ID. |
| `ipam_id` | IPAM ID. |
<!-- END_TF_DOCS -->
