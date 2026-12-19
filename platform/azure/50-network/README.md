# Azure 50-network

The hub network, inspection, hybrid links, edge and the shared AI gateway. Spec: docs/spec/azure.md sections 6 and 7.

## What it builds

| Module | What it does |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/azure/network-core | Virtual WAN, DDoS plan, central Private Link zones, AVNM with IPAM pools and security admin rules (Sydney only) |
| modules/azure/network-hub | Secured hub with routing intent, Azure Firewall Premium or Palo Alto Cloud NGFW, ExpressRoute Direct with MACsec, VPN, DNS Private Resolver |
| modules/azure/management-network | Private endpoints for state, logs, evidence, cost data and the platform vaults, and the subnet for the pipeline's runners (decision azure/0019) |
| modules/azure/edge | Front Door Premium with WAF, and the edge policies (Sydney only) |
| modules/azure/ai-gateway | The shared AI gateway in infra-ai-platform, connected to the Sydney hub (Sydney only). Its models must be on the GR-13 list or the plan stops |

Each region also gets a Key Vault for its link secrets. Set `firewall = { type = "paloalto", panorama_config_secret_id = "..." }` to run Palo Alto Cloud NGFW instead of Azure Firewall Premium.

## State and regions

One folder per region (`sydney`, `melbourne`, `singapore`), each its own state. Only `region.tf` differs, plus `ai.tf` in Sydney. Sydney applies first and creates the global pieces; Melbourne and Singapore read them from Sydney's state.

## By hand

- During the first build, once each region's Key Vault exists, the network team loads the MACsec CAK and CKN and the VPN pre-shared keys (`vpn-psk-<site>`). Terraform reads them, so they never sit in this repo.
- The link to AWS uses AWS Interconnect - multicloud with Azure Multicloud Interconnect where offered, ordered by hand (decision aws/0014). Singapore uses IPsec to AWS and GCP instead.

## Done when

Hubs run in all three regions, traffic between spokes and to the internet is inspected with either firewall, and no ranges overlap. A new public app is reachable only through Front Door, and a public IP without protection is flagged. Tested by `sydney/tests/network.tftest.hcl`.
