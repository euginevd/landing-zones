# azure/network-hub

One secured Virtual WAN hub per region (docs/spec/azure.md section 6):

- The hub with routing intent, so private and internet traffic both go through the hub firewall.
- Azure Firewall Premium (IDPS and threat intelligence in deny, DNS proxy, a baseline policy that blocks prod to nonprod), or Palo Alto Cloud NGFW managed from Panorama with `firewall = { type = "paloalto", ... }`.
- ExpressRoute Direct with MACsec (`GcmAesXpn256`) on both links, a Premium circuit and gateway, and site-to-site VPN with IKEv2 and AES-GCM as backup and as the IPsec fallback to other clouds.
- DNS Private Resolver in a small VNet with a fixed inbound IP, forwarding rules to on-premises and the other clouds, links to the central Private Link zones.
- The AVNM security admin deployment for the region, and hub connections for platform VNets such as identity.

MACsec keys, VPN pre-shared keys and the Panorama registration string live in Key Vault; the caller reads them.
