# GCP 50-network

One folder per region, each its own state; only `region.tf` differs. Sydney applies first and creates the global pieces; Melbourne and Singapore read them from Sydney's state (docs/spec/gcp.md sections 6 and 7, Google's Cross-Cloud Network design).

| Module | What it builds |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/gcp/network-core | Hub VPC and a Shared VPC per environment, the NCC hub, reserved internal ranges, Cloud DNS and PSC for Google APIs, the org firewall policy with inspection (Sydney only) |
| modules/gcp/network-region | Hub subnet, inbound DNS address, Cloud NAT, Cloud NGFW endpoints per zone, Dedicated Interconnect with MACsec and HA VPN, as NCC spokes |
| modules/gcp/edge | Global external Application Load Balancer with Cloud Armor, PSC backends, and the check for backends without Cloud Armor (Sydney only) |

Before the first apply the network team loads the VPN pre-shared keys (`vpn-psk-<site>-<code>`) into Secret Manager in infra-network and the MACsec keys into the interconnects; Terraform reads the PSKs, so they never sit in this repo.

Set `firewall = { type = "paloalto", intercept_endpoint_group = "..." }` to inspect with Palo Alto VM-Series through Network Security Integration instead of Cloud NGFW Enterprise.

Singapore has no interconnect: it uses IPsec to on-premises, AWS and Azure. The AWS link elsewhere uses AWS Interconnect - multicloud, and Azure uses Cross-Cloud Interconnect, both ordered by hand (docs/spec/network.md).

Done when: the hub spans all three regions, traffic between environments and to the internet is inspected, and no ranges overlap (step 6); a new public app is reachable only through the central load balancer, and one without Cloud Armor is flagged (step 7).
