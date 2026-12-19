# gcp/network-core

The global half of the GCP network (docs/spec/gcp.md section 6), built once from Sydney.

- A hub VPC in infra-network and a Shared VPC per environment (prod, nonprod, dev), global routing, default routes replaced by an explicit internet route that the org firewall inspects.
- Network Connectivity Center in mesh, every VPC a spoke, so routing across Sydney, Melbourne and Singapore is one policy. Environment separation is in the firewall, not the topology.
- Each VPC's ranges from the IP plan reserved as internal ranges per region; vending allocates team subnets from them.
- Cloud DNS: `gcp.bank.internal` for every VPC, forwarding to on-premises, AWS and Azure from the hub, peering zones from the Shared VPCs, inbound forwarding on the hub, query logging everywhere. Private Service Connect for Google APIs in every VPC.
- An org-level hierarchical firewall policy teams can't override: IAP and health checks passed down, high-risk ports denied, prod and lower environments kept apart, and every egress flow sent through the security profile group: Cloud NGFW Enterprise threat prevention by default, or Palo Alto VM-Series through Network Security Integration. Sandbox gets no private destinations.
