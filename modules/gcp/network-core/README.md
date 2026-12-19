# gcp/network-core

The global half of the GCP network (docs/spec/gcp.md section 6), built once from Sydney.

- A hub VPC in infra-network and a Shared VPC per environment (prod, nonprod, dev), global routing, default routes replaced by an explicit internet route that the org firewall inspects.
- Network Connectivity Center in mesh, every VPC a spoke, so routing across Sydney, Melbourne and Singapore is one policy. Environment separation is in the firewall, not the topology.
- Each VPC's ranges from the IP plan reserved as internal ranges per region; vending allocates team subnets from them.
- Cloud DNS: `gcp.bank.internal` for every VPC, forwarding to on-premises, AWS and Azure from the hub, peering zones from the Shared VPCs, inbound forwarding on the hub, query logging everywhere. Private Service Connect for Google APIs in every VPC.
- An org-level hierarchical firewall policy teams can't override: IAP and health checks passed down, high-risk ports denied, prod and lower environments kept apart, and every egress flow sent through the security profile group: Cloud NGFW Enterprise threat prevention by default, or Palo Alto VM-Series through Network Security Integration. Sandbox gets no private destinations.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `dns_forwarders` | Domain => DNS servers: on-premises, and the AWS and Azure inbound resolvers. | `map(list(string))` | n/a | yes |
| `labels` | Labels. | `map(string)` | n/a | yes |
| `org_id` | Organisation ID. | `string` | n/a | yes |
| `projects` | Project IDs: network (hub) and the Shared VPC hosts prod, nonprod and dev. | `object(…)` | n/a | yes |
| `regions` | Region folder => location and ranges (from platform-config networks). | `map(…)` | n/a | yes |
| `sandbox_folder` | Sandbox folder (folders/<id>): no route to the corporate network. | `string` | n/a | yes |
| `firewall` | Inspection: ngfw (Cloud NGFW Enterprise) or paloalto (VM-Series through Network Security Integration). | `object(…)` | `{"type": "ngfw"}` | no |
| `internal_zone` | GCP's subdomain of the internal namespace. | `string` | `"gcp.bank.internal"` | no |

## Outputs

| Name | Description |
| --- | --- |
| `dns` | Internal zone and forwarded domains. |
| `hub_id` | NCC hub ID. |
| `internal_ranges` | region/vpc => reserved internal range ID and CIDR, for vending. |
| `networks` | VPC key => id, self link and project. |
| `org_rules` | Org firewall rules by name: direction, action and ranges. |
| `security_profile_group` | Inspection profile group, and which firewall it uses. |
| `spokes` | VPC spokes on the hub. |
<!-- END_TF_DOCS -->
