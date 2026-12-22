# GCP spec

Follows Google’s enterprise foundations blueprint and its landing zone design guides, as current in December 2026. The blueprint’s terraform-example-foundation is the reference; the repo builds its own numbered layers from Google’s Cloud Foundation Toolkit and Fabric modules, run by GitHub Actions instead of Cloud Build. Regions: australia-southeast1 (Sydney, home region), australia-southeast2 (Melbourne) and asia-southeast1 (Singapore). The cross-cloud specs apply here unchanged: [identity](identity.md), [network](network.md), [guardrails](../standards/guardrails.md) and [tooling](tooling.md).

Where the group departs from Google’s defaults, the section says so and why.

## 1. Bootstrap

Layer 00, run once by hand.

- A seed project, sec-tf-seed, in the Bootstrap folder: Terraform state in a Cloud Storage bucket with versioning and a customer-managed key, and the service accounts the pipeline acts as.
- GitHub Actions signs in through Workload Identity Federation, trusting only this repo, with a read-only plan service account and a deploy one. No service account keys.
- Google’s blueprint also creates a Cloud Build project; the group skips it, since GitHub Actions is the pipeline everywhere.

Done when: terraform init works against remote state, and the pipeline impersonates both service accounts with no key.

## 2. Org

Layer 10. Google’s blueprint arranges folders by environment, and the group follows it.

| Folder | Holds |
| --- | --- |
| Bootstrap | sec-tf-seed: state and pipeline service accounts |
| Common | sec-log-archive, sec-security-tooling, sec-forensics, sec-recovery, infra-identity, infra-ai-platform, infra-shared-services |
| Network | infra-network: the hub, inspection, interconnects and DNS, plus a Shared VPC host project per environment |
| Production, Nonproduction, Development | Team projects, by environment (test lives in Nonproduction) |
| Sandbox | Experiments, no customer data, no route to the corporate network |
| Policy Staging | Copies of real projects for testing new policies (group addition) |
| Transitional | Existing projects on their way in (group addition) |
| Decommissioned | Projects waiting to be deleted (group addition) |

- Environment folders differ from Azure, where Microsoft advises against them. Each cloud follows its own vendor’s guidance; the environment tag means the same thing in all three.
- Folder and project creation is limited to the deploy service account.

Done when: the folders exist in code, and no one but the pipeline can create a project.

## 3. Identity

Layer 20.

- Cloud Identity federated with Entra ID for sign-in, with users and groups provisioned by SCIM from Entra. Group-based IAM only; no grants to individual users.
- Team members get Viewer on their projects. Platform groups get admin roles just in time through Entra PIM for groups, with Google’s Privileged Access Manager for time-boxed grants inside GCP.
- Each team’s deploy service account trusts only the team’s repo through Workload Identity Federation.
- Every AI agent gets its own Agent Identity on Gemini Enterprise Agent Platform.
- Managed Service for Microsoft Active Directory in infra-identity, only for servers that must join a domain, with a trust to the on-premises AD.
- Two break-glass super admin accounts in Cloud Identity, not federated, with sign-in alerts to Sentinel.

![Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert](../images/identity.svg)

Done when: each group signs in with exactly the access it should have, and admin roles expire on their own.

## 4. Logging

Layer 30.

- Org-level aggregated log sinks send audit, flow, DNS and firewall logs to log buckets in sec-log-archive, with retention locked for seven years.
- Data Access audit logs on for services that hold customer data.
- A Pub/Sub export feeds Sentinel, and Security Command Center findings go the same way.

Done when: an action in any project shows up in sec-log-archive and in Sentinel, and log sinks can’t be removed.

## 5. Security

Layer 40.

- Organization Policy carries the guardrails from docs/standards/guardrails.md, Google’s managed constraints first, then custom constraints, each tagged with its GR ID. New policies run in dry-run mode on Policy Staging first.
- IAM deny policies stop anyone but the deploy service accounts and break-glass from changing resources outside Sandbox.
- Security Command Center Enterprise at org level: posture, threat detection, vulnerability findings and compliance reporting against CIS and the ISM.
- Secure by default at vending: no default network, no external IPs, uniform bucket access, public access prevention, OS Login, Shielded VMs, no service account keys, and only the group’s domain allowed in IAM.
- Access Transparency and Access Approval, so Google staff access to group data is logged and needs approval.
- Data perimeter in phase two (GR-12): VPC Service Controls perimeters around projects that hold customer data.

Done when: a person can’t change a resource outside Sandbox, and Security Command Center shows every project.

## 6. Network

Layer 50, per region. Follows Google’s Cross-Cloud Network design.

![Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints](../images/network.svg)

- Network Connectivity Center as the hub, with a Shared VPC per environment as a spoke, so routing across the three regions is one policy, like Cloud WAN in AWS and Virtual WAN in Azure.
- Inspection in the hub: Google Cloud NGFW Enterprise by default, or Palo Alto VM-Series, the group’s choice, through Network Security Integration and managed from Panorama.
- Dedicated Interconnect from Sydney and Melbourne, encrypted with MACsec, with HA VPN as backup. Links to AWS and Azure follow docs/spec/network.md.
- Address ranges come from GCP’s block of the IP plan, reserved per Shared VPC and handed out at vending.
- Cloud DNS with forwarding to on-premises and the other clouds; Private Service Connect for Google APIs and shared services.
- Hierarchical firewall policies at org and folder level that team rules can’t override.

Done when: the hub spans all three regions, traffic between environments and to the internet is inspected, and no ranges overlap.

## 7. Edge

- Ingress through a global external Application Load Balancer with Cloud Armor in infra-network, reaching team services through Private Service Connect, like CloudFront in AWS and Front Door in Azure.
- Cloud Armor’s WAF rules and Adaptive Protection on every public endpoint; direct ingress is an approved exception with Cloud Armor still forced on.

Done when: a new public app is reachable only through the central load balancer, and one without Cloud Armor is flagged.

## 8. Backup

- Google Backup and DR Service covers Google managed services; Commvault covers servers and databases across clouds (see docs/spec/tooling.md).
- Backup vaults with enforced retention, so backups can’t be deleted early, copied to Melbourne.
- Backup plans applied by label.

Done when: a labelled resource is backed up, can’t be deleted early, and restores in Melbourne.

## 9. Vending

Built on Google’s project factory module, run by GitHub Actions. Requests come through the same ServiceNow catalog items as AWS and Azure (Overview 1.2).

- A request file creates the project in the right environment folder, attaches it to that environment’s Shared VPC with its own subnets, and links billing.
- Vending adds the deploy service account, Viewer for the team’s Entra group, labels, a budget with alerts at 80% and 100%, and backup labels.
- The team’s repo is created from templates/team-repo/.
- Modify requests edit the request file, and the pipeline reapplies.

Decommission follows the same steps as Azure: move the project to Decommissioned, detach it from the Shared VPC and remove access, keep logs for the retention period, then delete it after a 30-day hold. Google keeps a deleted project recoverable for 30 days before removing it.

Done when: one request file produces a project and a repo the team can deploy from.

## 10. Transitional

Layer 60.

- Existing projects move into the Transitional folder with organization policies in dry-run.
- Each one is remediated, then moved to its environment folder.

Done when: a sample existing project moves from Transitional to Production with no policy failures.

## 11. AI

Follows Google’s guidance for Gemini Enterprise Agent Platform and secure AI agents.

- infra-ai-platform holds the shared AI gateway on Apigee, with per-team model access and quotas, and approved agent templates.
- Team agents run on Agent Runtime in their own projects, each with its own Agent Identity, behind Agent Gateway.
- Models reached only through Private Service Connect, inside a VPC Service Controls perimeter, from an allowed-models list set by organization policy.
- Model Armor on every prompt and response, catching prompt injection and sensitive data.
- Only regional endpoints in Sydney or Melbourne for customer data.
- Security Command Center’s AI protection watches agents and models, with alerts to Sentinel.

Done when: the AML agents can call an approved model privately in Australia, and a model outside the list is refused.

## 12. Operations

- VM Manager for patching and inventory, with the Ops Agent on every server.
- Cloud Monitoring alerts for the platform, feeding Datadog.
- Billing budgets, and billing export to BigQuery split by the cost centre label.
- Certificate Manager and CA Service, with Venafi keeping the inventory across clouds.

Done when: patch status shows for every server, and a platform fault raises an alert.

## 13. Group controls

- Approved services: an organization policy that limits which services can be used, extended by request once a service is risk-assessed.
- Key custody: Cloud KMS customer-managed keys by default; restricted data on Cloud External Key Manager with keys held in the group’s Thales HSMs, one crypto space per company ([0069](../decisions/0069-company-keys.md)).
- Retention: seven years, in locked log buckets and backup vaults.
- Disaster recovery by tier, using Sydney and Melbourne; each tier tested yearly.
- Liens on platform projects so they can’t be deleted by mistake.
- Incident response: runbooks in docs/runbooks/, evidence copied to sec-forensics with a signed custody manifest, and Sentinel for triage.
- Commercial: the group’s Google agreement, with committed use discounts bought centrally.

Done when: an unapproved service is refused, and a DR test for one critical workload passes.
