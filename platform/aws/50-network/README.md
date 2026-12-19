# AWS 50-network

One folder per region, each its own state; only `region.tf` differs. Sydney applies first and creates the global pieces (IPAM, Cloud WAN core network, Direct Connect gateway, IPAM and Firewall Manager delegation, CloudFront edge policies); Melbourne and Singapore read them from Sydney's state.

| Module | What it builds |
| --- | --- |
| modules/shared/ip-plan | The cross-cloud IP plan; the layer refuses to plan if any ranges overlap |
| modules/aws/network-core | IPAM pools per region and environment, Cloud WAN core network and policy, DX gateway |
| modules/aws/network-hub | Inspection VPC, endpoints VPC, Resolver, Route 53 Profile, hybrid links |
| modules/aws/edge-region | Firewall Manager: WAF, Shield Advanced, security group audit and baseline, DNS Firewall |

Set `firewall_vendor = "paloalto"` and `ngfw_endpoint_service_name` to swap AWS Network Firewall for Palo Alto Cloud NGFW.

Done when: the core network spans all three regions, segments stay isolated, and no ranges overlap (step 6); a new load balancer gets a WAF automatically, and an open security group gets flagged (step 7).
