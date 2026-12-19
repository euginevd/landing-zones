# GCP 50-network

The hub network, inspection, hybrid links and edge, following Google's Cross-Cloud Network design. Spec: docs/spec/gcp.md sections 6 and 7.

## What it builds

| Module | What it does |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/gcp/network-core | Hub VPC and a Shared VPC per environment, the NCC hub, reserved internal ranges, Cloud DNS and PSC for Google APIs, the org firewall policy with inspection (Sydney only) |
| modules/gcp/network-region | Hub subnet, inbound DNS address, Cloud NAT, Cloud NGFW endpoints per zone, Dedicated Interconnect with MACsec and HA VPN, as NCC spokes |
| modules/gcp/edge | Global external Application Load Balancer with Cloud Armor, PSC backends, and the check for backends without Cloud Armor (Sydney only) |

Set `firewall = { type = "paloalto", intercept_endpoint_group = "..." }` to inspect with Palo Alto VM-Series through Network Security Integration instead of Cloud NGFW Enterprise.

## State and regions

One folder per region (`sydney`, `melbourne`, `singapore`), each its own state. Only `region.tf` differs. Sydney applies first and creates the global pieces; Melbourne and Singapore read them from Sydney's state. Singapore has no interconnect: it uses IPsec to on-premises, AWS and Azure.

## By hand

- Before the first apply, the network team loads the VPN pre-shared keys (`vpn-psk-<site>-<code>`) into Secret Manager in infra-network and the MACsec keys into the interconnects. Terraform reads the PSKs, so they never sit in this repo.
- The AWS link uses AWS Interconnect - multicloud and the Azure link uses Cross-Cloud Interconnect, both ordered by hand (docs/spec/network.md).

## Done when

The hub spans all three regions, traffic between environments and to the internet is inspected, and no ranges overlap. A new public app is reachable only through the central load balancer, and one without Cloud Armor is flagged. Tested by `sydney/tests/network.tftest.hcl`.
