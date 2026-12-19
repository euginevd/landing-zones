---
type: reference
owner: network team
status: current
last-reviewed: 2026-12-19
---

# Network spec


Each cloud runs its own hub, set out in its cloud spec. This spec sets the rules they share, so the three clouds and the data centres behave as one network.

*Diagram: Every cloud and the data centres meet over private links (Multi-cloud network · on-premises, three hubs, private links)*

## 1. IP plan

One address plan across all four places, so nothing ever overlaps. It’s a starting allocation, checked against the bank’s existing ranges before any build.

| Place | Range | Split |
| --- | --- | --- |
| On-premises | Existing ranges, kept as they are | Owned by the network team |
| AWS | 10.64.0.0/11 | One block per region, then per environment |
| Azure | 10.96.0.0/11 | One block per region, then per environment |
| GCP | 10.128.0.0/11 | One block per region, then per environment |

Each cloud hands out ranges from its block automatically at vending: IPAM in AWS, IPAM pools in Azure Virtual Network Manager, and a reserved range per Shared VPC in GCP.

## 2. Trust zones

The same zones in every cloud: prod, nonprod, shared, hybrid and inspection.

- Traffic between zones, or between clouds, always passes inspection.
- Prod and nonprod never talk directly.
- Singapore carries no Australian customer data, so it never joins a zone that does.

## 3. Links

| Link | Primary | Backup |
| --- | --- | --- |
| On-premises to AWS | Direct Connect from Sydney and Melbourne, MACsec encrypted | Site-to-Site VPN |
| On-premises to Azure | ExpressRoute Direct from Sydney and Melbourne, MACsec encrypted | VPN gateway |
| On-premises to GCP | Dedicated Interconnect from Sydney and Melbourne, MACsec encrypted | HA VPN |
| AWS to GCP | AWS Interconnect – multicloud, generally available since April 2026 | IPsec VPN |
| AWS to Azure | AWS Interconnect – multicloud with Azure Multicloud Interconnect, generally available since November 2026 | IPsec VPN |
| Azure to GCP | Cross-Cloud Interconnect | IPsec VPN |

Traffic between clouds is inspected on both sides, and every link is encrypted.

## 4. Traffic

The same standards apply in every cloud; each cloud spec says how.

| Flow | Standard |
| --- | --- |
| Ingress | Central through each cloud’s edge with a web application firewall: CloudFront in AWS, Front Door in Azure, Cloud Load Balancing with Cloud Armor in GCP |
| Egress | Central through an inspection hub in each region, running the native firewall by default or Palo Alto as the bank’s choice (see docs/spec/tooling.md) |
| East-west | Inspected between zones, not within one |
| Platform services | Private endpoints only, no public endpoints |

Not everything goes through the inspection hubs, by design:

- Calls to cloud APIs through private endpoints (VPC endpoints, Private Link, Private Service Connect) and gateway endpoints for S3 stay in the spoke. They're controlled by endpoint policies and GR-12, not the firewall.
- Traffic inside one VPC, VNet or subnet, and between zones in one region, isn't inspected unless it crosses a trust zone.
- Managed services replicate and back up over the provider's network (cross-region replication, backup copies, managed database replicas).
- Control-plane traffic, the console and provider telemetry never touch the bank's network.
- DNS queries go to the cloud's resolver and are filtered there (section 5), not at the firewall.

Inspection needs symmetric routing. AWS sets appliance mode on the inspection hub's transit gateway attachment, Azure uses routing intent on the virtual hub, and GCP inspects in place, through Cloud NGFW Enterprise endpoints in each zone or the Palo Alto intercept endpoint group, so routing symmetry doesn't arise there.

Exceptions follow the same rule everywhere: same trust zone, heavy traffic, approved and recorded with an owner and an expiry date.

## 5. DNS

- One internal namespace, bank.internal, with a subdomain per cloud: aws, azure and gcp.
- Resolvers forward between clouds and on-premises: Route 53 Resolver endpoints, Azure DNS Private Resolver and Cloud DNS forwarding zones.
- DNS filtering on every network: Route 53 DNS Firewall, Azure Firewall DNS proxy and Cloud DNS response policies.

Done when: the address plan has no overlaps across all four places, and a test machine in each cloud resolves and reaches on-premises and the other clouds only through inspection.
