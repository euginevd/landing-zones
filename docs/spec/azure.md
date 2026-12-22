# Azure spec

Follows Microsoft’s Azure landing zone conceptual architecture from the Cloud Adoption Framework, as current in December 2026, built with the Terraform Azure Verified Modules for Platform Landing Zone (ALZ). Regions: Australia East (Sydney, home region), Australia Southeast (Melbourne, its paired region) and Southeast Asia (Singapore). The cross-cloud specs apply here unchanged: [identity](identity.md), [network](network.md), [guardrails](../standards/guardrails.md) and [tooling](tooling.md).

Where the group departs from Microsoft’s defaults, the section says so and why.

## 1. Bootstrap

Layer 00, run once by hand.

- Terraform state in a storage account in the Management subscription, with versioning, soft delete, a customer-managed key and blob lease locking.
- A read-only plan identity and a deploy identity, both user-assigned managed identities with federated credentials trusting only this repo through GitHub OIDC. No client secrets.
- The ALZ accelerator’s bootstrap is the reference for what to create; the repo runs it in its own pipeline rather than the accelerator’s.

Done when: terraform init works against remote state, and the pipeline signs in as both identities with no stored secret.

## 2. Org

Layer 10. The standard ALZ management group hierarchy, from the avm-ptn-alz module and the Azure Landing Zones Library.

| Management group | Holds |
| --- | --- |
| reef (intermediate root) | Policies that apply everywhere, such as allowed regions and required tags |
| Platform › Management | infra-management: Log Analytics workspace, Azure Monitor Baseline Alerts, Update Manager, Compute Gallery golden images |
| Platform › Connectivity | infra-connectivity: Virtual WAN, hubs, Palo Alto Cloud NGFW, ExpressRoute, DNS, Front Door |
| Platform › Identity | infra-identity: domain services for servers that need to join a domain |
| Platform › Security | sec-security-tooling: Microsoft Sentinel, Defender for Cloud exports, security automation; sec-forensics for isolated investigations; sec-recovery for clean restores in Australia Southeast, with no peering, gateways or internet path (decision 0078) |
| Landing zones › Corp | Team subscriptions reached only privately |
| Landing zones › Online | Team subscriptions with approved internet-facing apps |
| Sandbox | Experiments, no customer data, cut off from the corporate network |
| Decommissioned | Subscriptions waiting to be cancelled |
| Transitional | Existing subscriptions on their way in (group addition) |

- The Security management group and subscription follow Microsoft’s 2025 addition to ALZ.
- No Prod and NonProd management groups. Microsoft advises against splitting by environment, so environment rules come from the environment tag and the subscription, not the hierarchy. This differs from the AWS OU layout on purpose.
- Policy testing uses a canary copy of the hierarchy (reef-canary) in the same tenant, as Microsoft recommends, instead of the Policy Staging OU used in AWS.
- Management group creation is limited to the deploy identity through hierarchy settings.

Done when: the hierarchy exists in code, the canary copy matches it, and no one but the pipeline can create a management group.

## 3. Identity

Layer 20. Entra ID is native here, so most of docs/spec/identity.md applies directly.

- Team members get Reader on their subscriptions; platform groups get roles through Entra Privileged Identity Management (PIM), just in time.
- Each team’s deploy identity is a user-assigned managed identity with a federated credential that trusts only the team’s repo.
- Every AI agent gets its own Microsoft Entra Agent ID.
- Microsoft Entra Domain Services in infra-identity, only for servers that must join a domain, with a trust to the on-premises AD.
- Two break-glass accounts, excluded from conditional access, with sign-in alerts to Sentinel.

![Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert](../images/identity.svg)

Done when: each group signs in with exactly the access it should have, and admin roles expire on their own.

## 4. Logging

Layer 30.

- One central Log Analytics workspace in infra-management for operations, as ALZ recommends, and a Sentinel workspace in sec-security-tooling for security.
- Diagnostic settings and the Azure Monitor Agent pushed by policy (ALZ’s DeployIfNotExists initiatives), so new resources log from day one.
- Every subscription's activity log goes to the Sentinel workspace and is exported from there, with Entra sign-in logs, to a storage account with an immutability policy, kept for seven years. The Sentinel data lake holds long-term searchable copies.

Done when: an action in any subscription shows up in both workspaces, and log settings can’t be removed.

## 5. Security

Layer 40.

- The ALZ default policy initiatives, assigned at their usual management groups, then the group’s guardrails from docs/standards/guardrails.md, each Azure Policy tagged with its GR ID.
- The Microsoft Cloud Security Benchmark and the Australian Government ISM PROTECTED initiative for compliance reporting in Defender for Cloud.
- Microsoft Defender for Cloud on every subscription: CSPM plus the Servers, Containers, Storage, Key Vault and databases plans. Defender for Endpoint auto-deploy stays off, since Cortex XDR is the EDR.
- New policies run in DoNotEnforce mode on the canary hierarchy first, then enforce.
- Secure by default at vending: no public IPs in Corp, public network access off on PaaS services, secure transfer with TLS 1.2 or higher, and the Defender plans on, the same baseline as new AWS accounts.
- Data perimeter (GR-12): private endpoints only from day one. Phase two adds Network Security Perimeter around PaaS services, and conditional access for workload identities.

Done when: a person can’t change a resource outside Sandbox, and Defender for Cloud shows every subscription against the benchmark.

## 6. Network

Layer 50, per region. Microsoft offers two topologies; the group uses Virtual WAN, which Microsoft recommends for several regions with several on-premises sites, and which mirrors Cloud WAN in AWS.

![Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints](../images/network.svg)

- One Virtual WAN with a secured hub in each region. Routing intent sends private and internet traffic through the hub’s firewall: Azure Firewall Premium by default, or Palo Alto Cloud NGFW, the group’s choice, running in the hub as a managed service and managed from Panorama.
- ExpressRoute Direct from Sydney and Melbourne into the hubs, encrypted with MACsec as in AWS, with site-to-site VPN as backup. Links to AWS and GCP follow docs/spec/network.md.
- Azure Virtual Network Manager hands out address space from Azure’s block of the IP plan through IPAM pools, and applies security admin rules that team network security groups can’t override.
- A management network per region with private endpoints for the platform's own stores, and the subnet for pipeline runners (decision azure/0019).
- DNS Private Resolver and the private DNS zones for private endpoints, all in infra-connectivity, with policy linking new private endpoints automatically.
- Team VNets in Corp have no public IPs and attach to the hub at vending.
- Exceptions follow docs/spec/network.md: same trust zone, heavy traffic, approved and recorded.

Done when: hubs run in all three regions, traffic between spokes and to the internet is inspected with either firewall, and no ranges overlap.

## 7. Edge

- Ingress through Azure Front Door Premium in infra-connectivity, with its WAF and Private Link origins, so team apps stay private, like CloudFront in AWS.
- Direct ingress, as an approved exception, uses Application Gateway with WAF, forced on by policy.
- DDoS Network Protection on public IPs in the critical tier.

Done when: a new public app is reachable only through Front Door, and a public IP without protection is flagged.

## 8. Backup

- Azure Backup covers Azure managed services; Commvault covers servers and databases across clouds (see docs/spec/tooling.md).
- Backup vaults in each subscription and a central vault in infra-management, with immutability locked, soft delete always on, and cross-region restore to Australia Southeast.
- Backup policies applied by tag through Azure Policy, and watched in Azure Business Continuity Center.

Done when: a tagged resource is backed up, can’t be deleted early, and restores in Melbourne.

## 9. Vending

Built on Microsoft’s subscription vending module (avm-ptn-alz-sub-vending), run by GitHub Actions. Requests come through the same ServiceNow catalog items as AWS, Create, Modify and Decommission (Overview 1.2); the cloud is just a field on the request.

- A request file creates the subscription, places it in Corp or Online, and connects its VNet to the regional hub with an address block from the IPAM pool.
- Vending adds the deploy identity, Reader for the team’s Entra group, tags, a budget with alerts at 80% and 100%, and backup tags.
- The team’s repo is created from templates/team-repo/.
- Modify requests edit the request file, and the pipeline reapplies: network access, budget, people’s access or a new environment.

Decommission runs in steps, so nothing is lost by mistake:

1. The subscription moves to the Decommissioned management group, where policy blocks any new resources.
2. Its VNet is disconnected from the hub, and every role assignment is removed except the platform’s.
3. Logs stay in the central workspaces and immutable storage for the full retention period.
4. After a 30-day hold, the pipeline cancels the subscription. Azure keeps it disabled for about 90 days, then deletes it.
5. ServiceNow is updated and the request file is archived.

AWS follows the same steps with its Suspended OU and account closure.

Done when: one request file produces a subscription and a repo the team can deploy from.

## 10. Transitional

Layer 60, following Microsoft’s guidance on moving existing environments into ALZ.

- Existing subscriptions move into the Transitional management group with policies in DoNotEnforce.
- Each one is remediated, then moved into Corp or Online.

Done when: a sample existing subscription moves from Transitional to Corp with no policy failures.

## 11. AI

Follows Microsoft’s AI Landing Zone and the baseline Microsoft Foundry architecture in an Azure landing zone.

- An infra-ai-platform subscription in Corp holds the shared AI gateway on API Management, with per-team model access and token limits, and approved agent templates.
- Team agents run on Microsoft Foundry Agent Service in their own subscriptions, in the standard setup with the team’s own storage and search, behind private endpoints.
- Local auth off, so no API keys; customer-managed keys; Azure AI Content Safety on every model.
- Only regional model deployments in Australia East or Southeast for customer data, never global ones, enforced by policy.
- Agent and model logs go to Log Analytics and on to Datadog.
- Defender for Cloud AI threat protection and AI security posture on every subscription that uses Foundry, with alerts to Sentinel.

Done when: the AML agents can call an approved model privately in Australia, and a global deployment is refused.

## 12. Operations

- Azure Update Manager for patching, and Azure Arc for on-premises servers, so one set of policies covers both.
- Azure Monitor Baseline Alerts (AMBA) through policy for the platform, feeding Datadog.
- Cost Management budgets and exports, split by the cost centre tag.
- Key Vault for certificates, with Venafi keeping the inventory across clouds.

Done when: patch status shows for every server, and a platform fault raises an alert.

## 13. Group controls

- Approved services: an allowed resource types policy, extended by request once a service is risk-assessed.
- Key custody: customer-managed keys by default; restricted data on Azure Managed HSM with keys brought from the group’s Thales HSMs, each company with its own keys ([0069](../decisions/0069-company-keys.md)).
- Retention: seven years, in immutable storage and locked backup vaults.
- Disaster recovery by tier, using Australia East and Southeast as the region pair; each tier tested yearly.
- Resource locks on platform resources, and tenant policies that stop subscriptions being created outside vending or moved in from other tenants.
- Commercial: the group’s Microsoft agreement, reservations and savings plans bought centrally.
- Incident response: runbooks in docs/runbooks/, evidence copied to sec-forensics with a signed custody manifest, and Sentinel for triage.

Done when: an unapproved service is refused, and a DR test for one critical workload passes.
