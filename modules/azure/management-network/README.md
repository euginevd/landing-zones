# azure/management-network

A small VNet per region that keeps the platform's own stores private (GR-03):

- Private endpoints for the Terraform state, log archive, forensics and cost accounts and the platform key vaults, registered in the central Private Link zones.
- A subnet for the pipeline's runners. Nothing can connect in to it.
- A security group on both subnets. Endpoints take HTTPS from the group's network only.

The caller connects the VNet to the regional hub, so traffic from other networks goes through the hub firewall. Used by each region of `platform/azure/50-network`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `code` | Region code, such as syd. | `string` | n/a | yes |
| `dns_servers` | The region's DNS Private Resolver address. | `list(string)` | n/a | yes |
| `location` | Azure region. | `string` | n/a | yes |
| `private_dns_zone_ids` | Central Private Link zones: zone name => ID. Needs the blob and vault zones for the targets given. | `map(string)` | n/a | yes |
| `tags` | Tags. | `map(string)` | n/a | yes |
| `targets` | What to reach privately: name => resource ID and subresource (blob or vault). | `map(…)` | n/a | yes |
| `vnet_prefix` | The region's management range from platform-config. | `string` | n/a | yes |
| `reef_range` | Addresses allowed to reach the private endpoints. Spelled out because the VirtualNetwork tag isn't documented to cover networks behind a Virtual WAN hub. | `string` | `"10.0.0.0/8"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `endpoints` | Private endpoints: target name => subresource and DNS zone ID. |
| `inbound` | Inbound rules per subnet, for the tests. |
| `runner_subnet_id` | Subnet for the pipeline's own runners. |
| `vnet_id` | VNet to connect to the regional hub. |
<!-- END_TF_DOCS -->
