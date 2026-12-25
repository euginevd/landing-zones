# AWS spec

Follows AWS’s multi-account guidance and the AWS Security Reference Architecture (SRA), as current in December 2026. Base: AWS Control Tower landing zone 4.0. Regions: ap-southeast-2 (Sydney, home region), ap-southeast-4 (Melbourne) and ap-southeast-1 (Singapore), all governed by Control Tower.

## 1. Bootstrap

Layer 00, run once by hand.

- Management account with AWS Organizations, and the Control Tower landing zone set up with its CloudTrail, Config and AWS Backup integrations on.
- State bucket in S3 with native locking and KMS encryption.
- A read-only plan role and a deploy role, trusted through GitHub OIDC from this repo only.

Done when: terraform init works against remote state, and the pipeline can assume both roles.

## 2. Org

Layer 10.

*Each platform account runs its services for the whole org.*

| Account | Delegated admin for | Holds |
| --- | --- | --- |
| org-management | None; it hands admin out to the accounts below | Organizations and all policy types (SCP, RCP, declarative, tag, backup, AI opt-out), Control Tower landing zone, consolidated billing, Budgets, cost and usage report, Cost Anomaly Detection |
| sec-log-archive | Security Lake | Org CloudTrail bucket, Config history bucket, VPC flow logs, DNS query logs, load balancer and CloudFront access logs, Security Lake data |
| sec-security-tooling | Security Hub and Security Hub CSPM, GuardDuty, Inspector, Macie, Detective, IAM Access Analyzer, Config, CloudTrail, Firewall Manager, Audit Manager, root access management | Config org aggregator and conformance packs, Firewall Manager policies, findings for the whole org |
| sec-backup-vault | None | Central backup vault per region with Vault Lock, multi-region KMS key |
| sec-backup-admin | AWS Backup | Backup Audit Manager reports and backup plans |
| sec-forensics | None | Isolated VPC, snapshot and evidence copies, investigation tooling |
| sec-recovery | None | Clean recovery: an empty Melbourne backup vault that takes copies from the central vault only, and a restore role for AWS Backup; an SCP with no exemptions stops peering, transit gateway, Cloud WAN, VPN, Direct Connect and internet gateways (decision 0078) |
| infra-identity | IAM Identity Center | Entra ID federation and SCIM sync, permission sets, AWS Managed Microsoft AD with a trust to on-premises AD, shared to team accounts that need domain-joined servers |
| infra-network | VPC IPAM, Network Manager | Cloud WAN core network, Direct Connect gateway, Interconnect multicloud, inspection VPCs with AWS Network Firewall or Palo Alto Cloud NGFW, CloudFront, endpoints VPCs, Route 53 Resolver endpoints, private hosted zones, DNS Firewall rules shared through RAM |
| infra-shared-services | Systems Manager | Private CA shared through RAM, golden machine images with the Cortex XDR and Qualys agents baked in, patch baselines, shared CI/CD runners |
| infra-ai-platform | None | Shared inference gateway, approved models and agent templates, Bedrock Guardrails, Agent Registry fleet view |
| infra-observability | None | CloudWatch cross-account monitoring, dashboards and alarms |
| Team accounts | None | The workload, Bedrock, local backup vault, deploy role and read-only access; every org-wide service above runs here as a member |

- Security OU: Control Tower’s Log Archive and Audit accounts (named sec-log-archive and sec-security-tooling), plus the two backup accounts, sec-forensics and sec-recovery.
- Infrastructure OU: network, identity, shared services, observability and AI platform accounts. Network changes are tested on the non-prod Cloud WAN segment first, so there’s no separate non-prod network account.
- Workloads OU, split into Prod and NonProd child OUs.
- Sandbox, Policy Staging, Exceptions, Transitional and Suspended OUs.

Done when: the OUs exist in code, are registered with Control Tower, and show no drift.

## 3. Identity

Layer 20.

- IAM Identity Center, delegated to infra-identity and federated with Entra ID, with a permission set per group: platform, SREs, CloudOps, security engineering and read-only.
- Team members get read-only access in their own accounts.
- Centralised root access management, delegated to sec-security-tooling, so member accounts hold no root credentials.
- Break-glass role, logged and alarmed.
- AWS Managed Microsoft AD in infra-identity, with a trust to the on-premises AD, for Windows servers that need to join a domain.
- IAM Identity Center replicated to Melbourne with its multi-Region support (generally available since 2026), using a multi-Region customer-managed KMS key, so people can still sign in if Sydney has an outage.
- Sign-in sessions kept short, ignoring AWS’s new option of sign-ins lasting up to 90 days.

![Identity and access across AWS, Azure and Google Cloud: phishing-resistant sign-in through Entra ID with no standing admin, keyless pipelines through GitHub OIDC, one identity per AI agent, and break-glass with its alert](../images/identity.svg)

Done when: each group signs in with exactly the access it should have, and no member account has a root password.

## 4. Logging

Layer 30, per region.

- Organisation CloudTrail and the Config aggregator from Control Tower, landing in Log Archive.
- VPC flow logs and Route 53 DNS query logs sent to Log Archive.
- No log store in Singapore: its logs land in Sydney ([decision 0084](../decisions/0084-singapore-logs.md)).
- Log buckets with S3 Object Lock and KMS encryption.
- Amazon Security Lake in the Log Archive account, in Sydney and Melbourne, collecting logs and findings in the open OCSF format, so Sentinel and Wiz can read AWS alongside Azure and GCP.

Done when: an action in any account shows up in Log Archive.

## 5. Security

Layer 40.

*A guardrail is an automatic rule that blocks or flags anything outside policy, such as a resource in an unapproved region.*

- Control Tower’s managed controls first, then custom ones written in policies/guardrails/.
- Organisation policies, the data perimeter and new-account defaults, all as code, are set out in 5.1 to 5.3.
- AWS Security Hub, the unified version, with Security Hub CSPM running posture checks against AWS Foundational Security Best Practices and CIS.
- Amazon GuardDuty in every account and region, with its S3, EKS, runtime, malware and RDS protection plans.
- Amazon Inspector scanning EC2, container images and Lambda.
- Amazon Macie finding customer data in S3.
- Amazon Detective for investigations, and IAM Access Analyzer for external and unused access.
- AWS Config conformance packs mapped to APRA CPS 234 and ASD Essentials.
- Encryption in transit: TLS 1.2 or higher only, enforced on S3 and other services through RCP and SCP conditions.
- New guardrails go to Policy Staging first.
- AWS Continuum, for continuous penetration testing and threat modelling, considered once the platform is live.

### 5.1 Org policies

Every policy type AWS Organizations offers as of December 2026, and how the group uses it. Authorization policies cap permissions; management policies set how services are configured.

| Policy | Kind | How we use it |
| --- | --- | --- |
| Service control policies (SCPs) | Authorization | Cap what our people and roles can do: writes only by deploy and break-glass roles outside Sandbox, three allowed regions, no turning off logging or security services, no leaving the org, no internet gateways outside infra-network |
| Resource control policies (RCPs) | Authorization | Only principals inside the org can reach our resources, and only a company’s own accounts and the platform can reach its Restricted data |
| Declarative policies for EC2 | Management | Secure defaults for every account (5.3) |
| Tag policies | Management | The seven required tags in [tagging.md](../standards/tagging.md), with allowed values |
| Backup policies | Management | Backup plans by tier, copying to the central vaults |
| AI services opt-out | Management | Stops AWS using the group’s data to improve its AI services |
| Security Hub policies | Management | Security Hub on with the same standards in every account |
| Amazon Inspector policies | Management | Inspector scanning on in every account |
| Amazon Bedrock policies | Management | Org-wide Bedrock settings, such as guardrails for AI workloads |
| Amazon S3 policies | Management | S3 settings at scale, such as blocking public access |
| Upgrade rollout policies | Management | Automatic upgrades land in non-prod before prod |
| Chat applications policies | Management | Limits which Slack or Teams channels can reach accounts; none for prod |

### 5.2 Data perimeter

*A data perimeter is a set of org-wide guardrails so that only trusted identities, from expected networks, can reach the group’s trusted resources.*

| Perimeter | Control | Built with |
| --- | --- | --- |
| Identity | Only our identities can reach our resources, or use our network | RCPs and VPC endpoint policies, keyed on the org ID |
| Company | Only a company’s own identities, and the platform, can reach its Restricted data | One RCP per company, attached to its Restricted accounts, keyed on account IDs ([aws/0028](../decisions/aws/0028-company-perimeter.md)) |
| Resource | Our identities can only reach resources in our org | SCPs and VPC endpoint policies, keyed on the resource’s org ID |
| Network | Our resources can only be reached from our networks | RCPs and SCPs, keyed on our VPCs and endpoints |

AWS’s data perimeter policy examples are the starting point, with exceptions for AWS services that act on our behalf.

### 5.3 New accounts

Secure by default: every account, including ones vended later, starts locked down.

- Declarative policies at the root: VPC Block Public Access in bidirectional mode, IMDSv2 required, serial console off, public sharing of machine images and snapshots blocked, and only AWS and golden images allowed.
- At vending: default VPCs deleted in every region, EBS encryption on by default, and S3 Block Public Access set at account level.
- No direct internet: Block Public Access plus an SCP that stops internet gateways outside infra-network. No public IPs, and all egress runs through central inspection. An approved direct-ingress exception adds a Block Public Access exclusion for that one subnet, and nothing more.

Done when: a console change by a person is blocked outside Sandbox, and findings from every account show in Security Hub.

## 6. Network

Layer 50, per region.

Hub and spoke: infra-network is the hub for every route in, out and across. Team VPCs are spokes that attach to Cloud WAN.

![Network in AWS, Azure and Google Cloud, private by default: ingress and egress through each cloud's edge, inspection in every cloud, hubs in Sydney and Melbourne with failover, hub and spoke, prod and nonprod spokes, hybrid links, links between clouds, the address plan, trust zones, DNS and private endpoints](../images/network.svg)

### 6.1 Core

- AWS’s block of the IP plan (see docs/spec/network.md), managed in VPC IP Address Manager (IPAM), with pools per region and environment shared through AWS Resource Access Manager (RAM).
- AWS Cloud WAN core network across Sydney, Melbourne and Singapore, with prod, nonprod, shared and hybrid segments, set by one network policy and watched in AWS Network Manager.

### 6.2 Traffic

Each flow has a standard pattern. Exceptions are allowed by request, approved by the platform and security teams, and recorded in policies/exceptions/.

| Flow | Standard | Allowed exception |
| --- | --- | --- |
| Ingress | Centralised: CloudFront in infra-network with WAF and Shield Advanced, reaching internal load balancers in team accounts privately through cross-account VPC origins, so team VPCs need no public subnets | Direct ingress in a team account (load balancer or API Gateway), with WAF still forced on by Firewall Manager |
| Egress | Centralised through the inspection VPC in each region, with NAT and the inspection firewall: AWS Network Firewall by default, Palo Alto Cloud NGFW as the group’s choice. A team VPC reaches nothing outside unless its request names approved destinations (6.6) | Sandbox only |
| East-west | Between accounts, inside a segment or across segments, through the inspection VPC by Cloud WAN service insertion | VPC peering for high-volume pairs inside one trust zone |
| Endpoints | Gateway endpoints for S3 and DynamoDB in every VPC; interface endpoints shared from one VPC per region | A team keeps its own interface endpoints where volume makes that cheaper |
| DNS | Route 53 Resolver for on-premises and cross-cloud names, DNS Firewall on every VPC | None |

### 6.3 Cost

- Hub and firewall charges are per GB, and all traffic between accounts is inspected. Heavy, trusted pairs use VPC peering by approval instead.
- VPC peering has no hourly or processing charge, so it’s the approved exception for heavy, trusted traffic.
- Gateway endpoints are free and keep S3 and DynamoDB traffic off NAT.
- Interface endpoints are shared per region, not repeated in every account.
- Non-prod uses a lighter firewall policy; inspection capacity scales by environment.
- Network spend is shown per team through the cost centre tag.

### 6.4 Exceptions

The rule for going direct: same trust zone, heavy traffic, approved and recorded in policies/exceptions/ with an owner and an expiry date.

| Pattern | Common cases | Why it’s allowed |
| --- | --- | --- |
| VPC peering | An app and its own data platform; analytics or ML pipelines moving large datasets; one app replicating between Sydney and Melbourne | No hourly or processing charge, lower latency, and peering doesn’t chain, so it can’t become a back door |
| AWS PrivateLink | One team’s service consumed by others across accounts | One-way access to a single service, and overlapping IP ranges don’t matter |
| No inspection | Traffic inside one VPC, and traffic to AWS services through gateway endpoints | Same risk on both sides; security groups, flow logs and GuardDuty still apply |

Never allowed: peering prod with non-prod, peering across trust zones or companies, or skipping inspection for anything internet-facing or touching on-premises.

### 6.5 Hybrid

- On-premises: AWS Direct Connect from two locations, Sydney and Melbourne, encrypted with MACsec, into the Direct Connect gateway and the hybrid segment, with Site-to-Site VPN as backup.
- Azure and GCP: AWS Interconnect – multicloud, a managed private link between clouds, generally available with Google Cloud since April 2026 and Azure since November 2026. It attaches to the Direct Connect gateway; IPsec VPN covers any region pair it doesn’t offer yet.

### 6.6 Team VPCs

A team that needs a network asks for it in the request's `network` block ([decision aws/0020](../decisions/aws/0020-team-vpc.md)). Without one, the account has no VPC.

- `vpc: true` builds a VPC in each of the team's accounts, with a /22 from the IPAM pool for its region and segment: prod accounts join the prod segment, dev and test join nonprod.
- Private subnets across three availability zones for critical workloads and two for the rest, with gateway endpoints for S3 and DynamoDB, and flow logs to Log Archive.
- No internet gateway or NAT. `internet: none` is the default, with no default route.
- `internet: approved` with a list of `destinations` adds a default route to the hub, whose firewall passes only the exact hosts behind each one ([decision aws/0033](../decisions/aws/0033-approved-egress.md)): `microsoft-sign-in` and `github` so far. The network team and security engineering approve it on the pull request.
- Routes go to the AWS block of the IP plan, and to the on-premises ranges as well when `onPrem: true`. That also lets the on-premises networks reach the app on 443 ([decision aws/0034](../decisions/aws/0034-on-premises-to-apps.md)).
- The shared Route 53 Profile is associated with the VPC, so the interface endpoints in infra-network and on-premises names resolve.
- The network team accepts each prod attachment. Nonprod ones join straight away.
- The team repo's GitHub environment gets `VPC_ID`, `SUBNET_IDS_JSON` and `EXECUTE_API_ID`, the shared endpoint a private API allows ([decision aws/0029](../decisions/aws/0029-services-for-app-teams.md)).

Done when: the core network spans all three regions, segments stay isolated, no ranges overlap, and a request with `vpc: true` gets a private VPC its team can deploy into.

## 7. Edge

AWS Firewall Manager, run from sec-security-tooling, applies these across every account and region, including accounts vended later:

- AWS WAF on every API Gateway, Application Load Balancer and CloudFront distribution, using AWS managed rule groups.
- AWS Shield Advanced on internet-facing resources in the critical tier.
- Security group policies: common baseline groups, and audits that flag overly open rules.
- Network Firewall or Palo Alto Cloud NGFW policies, and DNS Firewall policies.

Done when: a new load balancer gets a WAF automatically, and an open security group gets flagged.

## 8. Backup

- AWS Backup covers AWS managed services; Commvault covers servers and databases across clouds (see docs/spec/tooling.md).
- Control Tower’s AWS Backup integration: a central vault in every governed region in the central backup account, managed from the backup administrator account.
- A multi-region KMS key replicated to all three regions.
- Resources opt in by tag; Sydney backups copy to Melbourne.

Done when: a tagged resource is backed up locally and copied to the central vault.

## 9. Vending

Built in this repo and run by GitHub Actions from the same ServiceNow requests as Azure and GCP (Overview 1.2), using AWS’s Account Factory for Terraform (AFT) as a reference, not a dependency. The AFT version learned from is noted in docs/decisions/aws/.

- A request file creates the account through Organizations, in the right OU.
- The account is enrolled with Control Tower through its API.
- Vending then adds the deploy role trusting only the team’s repo, the read-only permission set, tags, a budget with alerts at 80% and 100%, backup tags and a KMS key.
- The team’s repo is created from templates/team-repo/.
- Modify requests change the account in place. Decommission runs in the same steps as Azure: the account moves to Suspended; the team's access goes, the pipeline roles lose their policies and the VPC leaves Cloud WAN; logs stay in the log archive; after the 30-day hold the VPC is deleted (its range goes back to IPAM) and the account is closed. `closeAfter` on the request is the close date.

Done when: one request file produces an enrolled account and a repo the team can deploy from.

## 10. Transitional

Layer 60.

- Existing accounts invited into the Transitional OU with detective controls only.
- Each one is remediated, enrolled in Control Tower, then moved to Workloads.

Done when: a sample existing account moves from Transitional to Workloads with no guardrail failures.

## 11. AI

Follows AWS’s enterprise agentic AI platform blueprint: a central platform account sets the paved road, and each team’s agents run in its own account.

- Amazon Bedrock reached only through VPC interface endpoints, with an SCP allow-list of approved models and Bedrock policies applying guardrails org-wide.
- infra-ai-platform holds the shared inference gateway (Bedrock Gateway) with per-team model access and spend limits, approved agent templates, Bedrock Guardrails and the Agent Registry fleet view of every agent in the org.
- Team agents run on Bedrock AgentCore in their own accounts: runtime, memory, and a gateway exposing only approved tools. RCPs keep AgentCore gateways inside the network perimeter.
- Each gateway has a platform-owned Cedar policy engine the team writes policies into, and Transaction Search is on in every team account and region, so agent spans reach CloudWatch for observability and online evaluation.
- Each agent gets its own identity through AWS IAM for agents, so CloudTrail records which agent did what.
- Model invocation logging to Log Archive, and customer-managed KMS keys.
- A web app can switch on AI without the agent pieces: Claude through Bedrock in Sydney and Melbourne, approved models only ([decision aws/0031](../decisions/aws/0031-web-app-ai.md)).
- Bedrock Gateway and IAM for agents were in preview at re:Invent 2026. They’re adopted from day one, since the repo is built for 2027 and previews usually reach general availability; per-team IAM roles stay as the fallback if one is delayed.

Done when: the AML agents’ account can call an approved model privately, and a blocked model is refused.

## 12. Operations

- AWS Systems Manager: Session Manager instead of SSH or bastions, Patch Manager for the group's patching targets, and inventory. Qualys reports patch status across clouds.
- AWS Assurance (generally available at re:Invent 2026) collecting evidence for APRA CPS 234 and ASD Essentials. Audit Manager only where the group already uses it (decision aws/0018).
- AWS Budgets, Cost Anomaly Detection and the cost and usage report, split by the cost centre tag.
- AWS Private CA for internal certificates, and ACM’s org-wide view of AWS certificates, run from infra-shared-services; Venafi keeps the inventory across clouds.
- CloudWatch cross-account observability into infra-observability, with shared dashboards and alarms for the SREs, fed on to Datadog.

Done when: an instance can be reached without SSH, and an audit evidence report runs where Audit Manager is in use.

## 13. Group controls

- Approved services: an SCP allow-list of AWS services that have been risk-assessed under CPS 230. A new service is added by request once it’s assessed.
- Key custody: KMS customer-managed keys by default. Restricted data uses a KMS external key store backed by the group’s Thales HSMs, with a separate area for each company ([0069](../decisions/0069-company-keys.md), see docs/spec/tooling.md).
- Retention: logs and backups kept for seven years, in Log Archive with Object Lock and in the central vaults with Vault Lock.
- Disaster recovery by tier: active-active across Sydney and Melbourne for critical, warm standby in Melbourne for important, backup and restore for standard. Each tier is tested at least once a year.
- Incident response: runbooks in docs/runbooks/, evidence copied to sec-forensics with a signed custody manifest, and AWS Security Incident Response for triage support.
- Commercial: Enterprise Support, Savings Plans bought centrally in org-management and shared across the org, and service quota templates applied at vending.
- Rogue accounts: AWS accounts can now be created with one command outside the org. Finance and expense checks find them, and they’re brought into Transitional.
- Route 53 record set protection on prod DNS records.

Done when: an unapproved service is refused, and a DR test for one critical workload passes.
