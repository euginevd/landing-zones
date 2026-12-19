# gcp/network-region

One region of the GCP network: the hub subnet with flow logs, the fixed inbound DNS address, Cloud NAT per VPC, Cloud NGFW Enterprise endpoints in every zone associated with every VPC (or Palo Alto intercept associations), and the hybrid links: Dedicated Interconnect pairs with MACsec, and HA VPN with IKEv2 and AES-GCM-256, both joined to the NCC hub as spokes. VPN pre-shared keys and MACsec keys are loaded into Secret Manager by the network team, never into this repo.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `code` | Region code. | `string` | n/a | yes |
| `hub_id` | NCC hub, for the hybrid spokes. | `string` | n/a | yes |
| `labels` | Labels. | `map(string)` | n/a | yes |
| `location` | GCP region. | `string` | n/a | yes |
| `networks` | VPCs from network-core: key => id, self_link, project. | `map(…)` | n/a | yes |
| `org_id` | Organisation ID, parent of the firewall endpoints. | `string` | n/a | yes |
| `ranges` | This region's ranges from platform-config. | `map(string)` | n/a | yes |
| `asn` | Cloud Router ASN for GCP. | `number` | `65520` | no |
| `firewall` | ngfw (zonal Cloud NGFW endpoints) or paloalto (intercept endpoint group). | `object(…)` | `{"type": "ngfw"}` | no |
| `interconnect` | Dedicated Interconnect pair with MACsec, or null where the region has none. | `object(…)` | `null` | no |
| `vpn_sites` | HA VPN peers: on-premises backup, and AWS or Azure where there's no interconnect. PSKs come from Secret Manager. | `map(…)` | `{}` | no |
| `zones` | Zones for firewall endpoints. | `list(string)` | `["a", "b", "c"]` | no |

## Outputs

| Name | Description |
| --- | --- |
| `dns_inbound_ip` | Inbound DNS forwarder IP. |
| `hub_subnet` | Hub subnet ID in this region. |
| `inspection` | Firewall type, and the VPCs and zones it covers. |
| `interconnect` | Interconnects and whether MACsec is on. |
| `nat` | Cloud NAT per VPC. |
| `vpn_tunnels` | VPN tunnels by site/index, with IKE version and cipher. |
<!-- END_TF_DOCS -->
