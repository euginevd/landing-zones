# Azure 50-network

One folder per region, each its own state; only `region.tf` differs, plus `ai.tf` in Sydney. Sydney applies first and creates the global pieces; Melbourne and Singapore read them from Sydney's state (docs/spec/azure.md sections 6 and 7).

| Module | What it builds |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/azure/network-core | Virtual WAN, DDoS plan, central Private Link zones, AVNM with IPAM pools and security admin rules (Sydney only) |
| modules/azure/network-hub | Secured hub with routing intent, Azure Firewall Premium or Palo Alto Cloud NGFW, ExpressRoute Direct with MACsec, VPN, DNS Private Resolver |
| modules/azure/management-network | Private endpoints for state, logs, evidence, cost data and the platform vaults, and the subnet for the pipeline's runners (decision azure/0019) |
| modules/azure/edge | Front Door Premium with WAF, and the edge policies (Sydney only) |
| modules/azure/ai-gateway | The shared AI gateway in infra-ai-platform, connected to the Sydney hub (Sydney only) |

Each region also gets a Key Vault for its link secrets. During the first build, once the vault exists and before the rest is applied, the network team loads the MACsec CAK and CKN and the VPN pre-shared keys (`vpn-psk-<site>`); Terraform reads them, so they never sit in this repo.

Set `firewall = { type = "paloalto", panorama_config_secret_id = "..." }` to run Palo Alto Cloud NGFW in the hubs instead of Azure Firewall Premium.

The link to AWS uses AWS Interconnect - multicloud with Azure Multicloud Interconnect where offered, which has no Terraform resource yet; it is ordered by hand and recorded in decision aws/0014. Singapore uses IPsec to AWS and GCP instead.

The AI gateway lives here, not in `40-security`, because it needs the Private Link zones and a hub connection. Its models must be on the GR-13 list or the plan stops.

Done when: hubs run in all three regions, traffic between spokes and to the internet is inspected with either firewall, and no ranges overlap (step 6); a new public app is reachable only through Front Door, and a public IP without protection is flagged (step 7).
