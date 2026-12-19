# azure/network-hub

One secured Virtual WAN hub per region (docs/spec/azure.md section 6):

- The hub with routing intent, so private and internet traffic both go through the hub firewall.
- Azure Firewall Premium (IDPS and threat intelligence in deny, DNS proxy, a baseline policy that blocks prod to nonprod), or Palo Alto Cloud NGFW managed from Panorama with `firewall = { type = "paloalto", ... }`.
- ExpressRoute Direct with MACsec (`GcmAesXpn256`) on both links, a Premium circuit and gateway, and site-to-site VPN with IKEv2 and AES-GCM as backup and as the IPsec fallback to other clouds.
- DNS Private Resolver in a small VNet with a fixed inbound IP, forwarding rules to on-premises and the other clouds, links to the central Private Link zones.
- The AVNM security admin deployment for the region, and hub connections for platform VNets such as identity.

MACsec keys, VPN pre-shared keys and the Panorama registration string live in Key Vault; the caller reads them.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `code` | Three-letter region code. | `string` | n/a | yes |
| `dns_prefix` | DNS resolver VNet range, a /24 from the region's shared range. | `string` | n/a | yes |
| `environments` | The region's environment ranges: env => cidr. | `map(string)` | n/a | yes |
| `hub_prefix` | Hub address prefix, a /23 from the region's shared range. | `string` | n/a | yes |
| `location` | Azure location. | `string` | n/a | yes |
| `log_analytics_workspace_id` | Operations workspace for firewall and gateway logs. | `string` | n/a | yes |
| `network_manager_id` | AVNM ID, to deploy the security admin rules in this region. | `string` | n/a | yes |
| `region_block` | The region's /13, for firewall rules. | `string` | n/a | yes |
| `security_admin_configuration_id` | AVNM security admin configuration to deploy. | `string` | n/a | yes |
| `virtual_wan_id` | Virtual WAN from azure/network-core. | `string` | n/a | yes |
| `dns_forwarders` | Conditional forwarding: domain => target DNS IPs (on-premises and other clouds). | `map(list(string))` | `{}` | no |
| `expressroute` | ExpressRoute Direct into this hub, MACsec encrypted. Null for none. | `object(…)` | `null` | no |
| `expressroute_port` | Key Vault secret URIs for the MACsec CAK and CKN, and the identity the port reads them with. | `object(…)` | `null` | no |
| `extra_vnet_ids` | Platform VNets to connect to the hub, such as identity: name => VNet ID. | `map(string)` | `{}` | no |
| `firewall` | Hub firewall: azure (Azure Firewall Premium, the default) or paloalto (Cloud NGFW managed from Panorama). | `object(…)` | `{"type": "azure"}` | no |
| `private_dns_zone_ids` | Central private DNS zones to link to this region's resolver VNet. | `map(string)` | `{}` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |
| `vpn_psks` | Pre-shared keys by site, read from Key Vault by the caller. | `map(string)` | `{}` | no |
| `vpn_sites` | IPsec sites: on-premises backup and other clouds. name => { ip, asn, bgp_peer, ranges, psk_secret_id }. | `map(…)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `connections` | Platform VNets connected to this hub. |
| `dns_resolver_ip` | Inbound resolver IP, the target for on-premises and other clouds. |
| `expressroute` | ExpressRoute Direct settings, or null. |
| `firewall` | Hub firewall type and the routing intent next hop. |
| `firewall_rules` | Baseline rule collections (Azure Firewall only). |
| `hub_id` | Virtual hub ID, where vending connects team VNets. |
| `idps_mode` | IDPS mode on Azure Firewall Premium. |
| `routing_intent` | Routing policies and their next hop. |
| `vpn_sites` | VPN sites and their IPsec settings. |
<!-- END_TF_DOCS -->
