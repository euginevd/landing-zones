# AWS 50-network

The hub network, inspection, hybrid links and edge protection. Spec: docs/spec/aws.md sections 6 and 7.

## What it builds

| Module | What it does |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/aws/network-core | IPAM pools per region and environment, Cloud WAN core network and policy, DX gateway |
| modules/aws/network-hub | Inspection VPC, endpoints VPC, Resolver, Route 53 Profile, hybrid links |
| modules/aws/edge-region | Firewall Manager: WAF, Shield Advanced, security group audit and baseline, DNS Firewall |

Set `firewall_vendor = "paloalto"` and `ngfw_endpoint_service_name` to swap AWS Network Firewall for Palo Alto Cloud NGFW.

## State and regions

One folder per region (`sydney`, `melbourne`, `singapore`), each its own state. Only `region.tf` differs. Sydney applies first and creates the global pieces (IPAM, Cloud WAN core network, Direct Connect gateway, IPAM and Firewall Manager delegation, CloudFront edge policies); Melbourne and Singapore read them from Sydney's state.

## By hand

The link to Azure and GCP uses AWS Interconnect - multicloud, ordered by hand (decision aws/0014).

## Done when

The core network spans all three regions, segments stay isolated, and no ranges overlap. A new load balancer gets a WAF automatically, and an open security group gets flagged. Tested by `sydney/tests/network.tftest.hcl`.
