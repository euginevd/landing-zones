# aws/network-hub

One region's hub in infra-network: an inspection VPC (AWS Network Firewall or Palo Alto Cloud NGFW, NAT, the only internet gateway outside Sandbox), a shared endpoints VPC with interface endpoints and Route 53 Resolver endpoints, a Route 53 Profile shared with the org, Cloud WAN attachments, and hybrid links (Direct Connect with MACsec, VPN backup, IPsec to other clouds).

Hub VPCs are carved from the region's `shared` range in the IP plan: inspection gets the first /20, endpoints the second.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `azs` | Two availability zones for the hub. | `list(string)` | n/a | yes |
| `core_network_arn` | Cloud WAN core network ARN, for routes. | `string` | n/a | yes |
| `core_network_id` | Cloud WAN core network ID. | `string` | n/a | yes |
| `dx_gateway_id` | Direct Connect gateway ID. | `string` | n/a | yes |
| `org_arn` | Organisation ARN; the Route 53 Profile is shared with the whole org through RAM. | `string` | n/a | yes |
| `region` | AWS region for this hub. | `string` | n/a | yes |
| `region_code` | Short region code used in names (syd, mel, sin). | `string` | n/a | yes |
| `shared_cidr` | This region's shared-environment range from the IP plan; hub VPCs are carved from it. | `string` | n/a | yes |
| `cloud_vpn_peers` | IPsec fallback to other clouds where AWS Interconnect - multicloud isn't offered: name => { ip, asn }. | `map(…)` | `{}` | no |
| `direct_connect` | Direct Connect into this region, encrypted with MACsec, with VPN backup. Null for none. | `object(…)` | `null` | no |
| `dns_forwarders` | Domain => DNS server IPs to forward to (on-premises, Azure, GCP). | `map(list(string))` | `{}` | no |
| `egress_allowed_domains` | Domains the hub lets out to the internet (TLS SNI and HTTP host). Everything else is dropped. | `list(string)` | see `variables.tf` | no |
| `firewall_vendor` | native (AWS Network Firewall) or paloalto (Palo Alto Cloud NGFW through a Gateway Load Balancer endpoint). | `string` | `"native"` | no |
| `interface_endpoints` | Interface endpoints shared from this region's endpoints VPC. | `list(string)` | see `variables.tf` | no |
| `internal_cidrs` | Private ranges reachable through the core network (all clouds and on-premises). | `list(string)` | `["10.0.0.0/8", "172.16.0.0/12"]` | no |
| `log_retention_days` | Days to keep firewall logs in this region's CloudWatch. One day in Singapore, whose logs are copied to Sydney as they arrive (decision 0084). | `number` | `90` | no |
| `ngfw_endpoint_service_name` | Cloud NGFW endpoint service name, when firewall_vendor is paloalto. | `string` | `null` | no |

## Outputs

| Name | Description |
| --- | --- |
| `dns_profile_id` | Route 53 Profile shared with every VPC (endpoint zones and forwarding rules). |
| `execute_api_endpoint_id` | Shared execute-api endpoint: a team's private API Gateway API allows calls through this one only. |
| `firewall_vendor` | Inspection firewall in use. |
| `resolver_inbound_endpoint_id` | Inbound Resolver endpoint, for on-premises and other clouds to forward to. |
| `vpc_cidrs` | Hub VPC CIDRs. |
| `vpc_ids` | Hub VPC IDs: inspection and endpoints. |
| `vpn_peers` | VPN peers attached to the hybrid segment. |
<!-- END_TF_DOCS -->
