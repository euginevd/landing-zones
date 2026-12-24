# Guardrails standard

*A guardrail is an automatic rule that blocks or flags anything outside policy, such as a resource in an unapproved region.*

## 1. Approach

Each control is written once, given an ID and mapped to APRA, ASD Essentials, CIS and the ISM. Each control then has a native build in each cloud. The intent stays the same everywhere; only the how differs. A new control gets its ID here before any cloud code is written.

## 2. Catalogue

All 14 controls are in place from day one, before any team arrives. GR-10, GR-11, GR-12 and GR-14 start in audit where the cloud allows it and are promoted to deny once their findings are clean: Azure assigns them to the group in DoNotEnforce and enforced on the canary (`live-audit` stage), Google Cloud runs them as a dry run at the organisation and enforced on Policy Staging, and AWS, whose SCPs and RCPs have no audit mode, keeps the GR-12 data perimeter RCP on Policy Staging while Security Hub and IAM Access Analyzer report across the organisation. Promotion is a one-line stage change, made with the guardrail owner's approval. How each is enforced differs by cloud, so that lives in one place only: the table in section 3.

| ID | Control | Domain | Phase |
| --- | --- | --- | --- |
| GR-01 | Allowed regions only | Data location | Day one |
| GR-02 | No direct internet | Network | Day one |
| GR-03 | No public storage | Data protection | Day one |
| GR-04 | Encryption with group-owned keys | Data protection | Day one |
| GR-05 | Only the pipeline writes | Identity and change | Day one |
| GR-06 | Logs can't be turned off | Visibility | Day one |
| GR-07 | Required tags | Visibility | Day one |
| GR-08 | Customer data stays in Australia | Data location | Day one |
| GR-09 | No long-lived keys | Identity and change | Day one |
| GR-10 | Encryption in transit | Data protection | Day one, audit first |
| GR-11 | Approved services only | Service governance | Day one, audit first |
| GR-12 | Trusted identities and networks only | Network and identity | Day one, audit first |
| GR-13 | Approved AI models only | Service governance | Day one |
| GR-14 | Backups on by tier | Resilience | Day one, audit first |

## 3. Enforcement boundaries and residual gaps

A guardrail is only as strong as the layer that enforces it. Four layers are used, and they aren't equal:

- **Native prevention**: the cloud refuses the API call, whoever makes it, except the principals the policy exempts.
- **Pipeline prevention**: the plan fails its policy tests (OPA, Checkov) before apply. It binds only changes that go through the pipeline.
- **Detection**: a finding is raised after the fact (Config, Azure Policy audit, Security Command Center, Security Hub), and someone has to act on it.
- **Procedural**: a person or process does it (access reviews, DR tests, contract terms). Nothing in code stops a miss.

Every native control exempts some principals so the platform can run and be recovered: the break-glass roles or accounts, the cloud's own service roles, and the vending execution roles (AWSControlTowerExecution, the platform deploy identity in Azure and GCP). Those exemptions are the main bypass path for every row below, which is why break-glass use alerts the SOC in all three clouds and the deploy identities are protected from changing their own trust (GR-05).

### By guardrail and cloud

| ID | AWS | Azure | GCP | Exclusions and residual gaps |
| --- | --- | --- | --- | --- |
| GR-01 Allowed regions only | Native: SCP region deny. Pipeline. | Native: allowed locations. Pipeline. | Native: resource locations constraint. Pipeline. | Global services (IAM, Route 53, CloudFront, Entra, Front Door, global load balancers) sit outside region rules and are exempted by design. |
| GR-02 No direct internet | Native: VPC Block Public Access (bidirectional, IPv4 and IPv6) and an SCP denying internet and egress-only gateways and Elastic IPs outside infra-network. Pipeline. | Native: deny public IP addresses (IPv4 and IPv6), which also stops NAT gateways and load balancers with public frontends in spokes. Pipeline. | Native: no external IPv4 or IPv6 on VMs and VPCs, internal-only protocol forwarding, no public IP on Cloud SQL. Pipeline. | These stop public addresses and internet gateways in workload networks. They don't stop every direct path: managed services with their own public endpoints (Lambda function URLs, API Gateway, App Service, Cloud Run and similar) are GR-12's job, and egress through the hub is allowed by design. The edge and network accounts are excluded so ingress and egress can work. |
| GR-03 No public storage | Native: S3 Block Public Access by org policy. Pipeline. | Native: deny public blob access. Pipeline. | Native: public access prevention and uniform bucket access. Pipeline. | Pre-signed URLs and SAS tokens can still share objects. They're short-lived and logged, not prevented. |
| GR-04 Encryption with group-owned keys | Detective: Config rules. Pipeline. | Native: customer-managed key policies. Pipeline. | Native: CMEK-only services constraint on the listed services. Pipeline. | AWS can't deny a create without a CMK across every service, so it's detective there. Services without customer-managed key support use provider keys and need an exception. |
| GR-05 Only the pipeline writes | Native: an SCP denies every action except a read-only list (Get, List, Describe and similar, sign-in, support and a few query actions) to all but deploy, break-glass, vending, StackSets and AWS service roles, outside Sandbox and Transitional. A second statement stops anyone but the platform deploy role, vending and break-glass changing pipeline roles or OIDC providers. Four more, for everyone but the identity admins: every role carries its account's vended `*-boundary`, is named with the caller's `lz-role-prefix` tag, never gets an admin managed policy, and no boundary is removed or edited (decisions aws/0021 and aws/0022). | No deny. People get Reader by design, and detection covers the rest: PIM alerts and Defender for Cloud. Inherited Owner or Contributor at a parent scope, Entra privileged roles (Global Administrator can elevate to User Access Administrator), managed identities and service principals can all write. | Native for listed permissions only: an IAM deny policy on every folder but Sandbox covers creating, changing and deleting the core resources in `deny-pipeline-only.yaml` (compute, networks, storage, GKE, Cloud Run, Cloud SQL, BigQuery and more), extended service by service. Deploy service accounts and break-glass are exempt. | Break-glass and the deploy identities can write by design, so their use is alerted and reviewed. AWS service roles and GCP permissions not on the list aren't bound. Team deploy identities in Azure and GCP can grant only an approved list of roles, never Owner or IAM admin, but can grant those inside their own scope. AWS team roles can do anything the boundary allows inside their own account. |
| GR-06 Logs can't be turned off | Native: an SCP denies stopping, changing or deleting CloudTrail trails, Config recorders and delivery channels, GuardDuty, Security Hub, Access Analyzer, Macie, Inspector, Security Lake, log groups, flow logs and Resolver query logging; Object Lock in compliance mode on the archive buckets; Control Tower's mandatory controls protect its log buckets, and an RCP on the Security OU stops anyone deleting the log files in them. | Native: deny deleting diagnostic settings; immutable archive storage for activity and Entra logs. | Native: org sinks and a locked retention bucket. | Covers only those services' configuration. It doesn't cover app logs, resource logs a team never turned on, or services outside the list, and it doesn't prove delivery, coverage or integrity. Sentinel rules in [detections/](../../detections/) alert on a silent source or a failing connector; the other checks are in [log-delivery-health.md](../runbooks/log-delivery-health.md). |
| GR-07 Required tags | Tag policies enforce allowed values only where a tag is present; required-tag reporting and the pipeline check catch missing tags. | Native: require-tags deny on indexed resource types. Resource types that don't support tags aren't covered. | Pipeline only, plus detection by asset inventory queries. | Resources created by cloud services on a team's behalf (snapshots, managed disks, service-created buckets) may arrive untagged. Asset inventory reports close the gap; they don't prevent it. The app-code format check ([tagging.md](tagging.md#enforcement)) is built in all three clouds but off. |
| GR-08 Customer data stays in Australia | Native: SCP limits confidential and restricted accounts to Sydney and Melbourne. Pipeline. | Native: allowed locations for the confidential and restricted classes. Pipeline. | Native: resource locations constraint on the Production folder. Pipeline. | On AWS the SCP goes on vended accounts, so the platform's own accounts rely on the pipeline. On Google Cloud, projects outside Production do too. Location rules cover where resources are created, not where data goes. Not covered by location alone: cross-region replication and backup copies, global services (IAM, DNS, CDN, some AI services), AI inference routed to another region (cross-region inference profiles, global model deployments), provider telemetry and support access, and data copied out by an app. Each needs its own control: replication rules, the AI gateway's region pinning, data-transfer monitoring, and contract terms with each provider. |
| GR-09 No long-lived keys | Native: SCP denies creating IAM user access keys. | Native: app management policy refuses new client secrets. | Native: service account key creation disabled. | Preventing new keys doesn't remove old ones. Brownfield accounts are checked at intake (60-transitional blocks a move while keys exist), and existing keys need continuous detection (Security Hub IAM.3 and unused-credential checks, Entra credential reports, SCC user-managed key findings) with a revocation runbook. |
| GR-10 Encryption in transit | Native: RCP and SCP deny non-TLS requests to S3 and other services that support `aws:SecureTransport`, and TLS 1.2 on load balancer listeners. | Native: secure transfer required on storage, minimum TLS on supported services. | Native: TLS policy on load balancers (canary). | Each service enforces transit encryption its own way, and some paths aren't covered by any policy: traffic inside a VPC between instances, database client connections unless the engine requires TLS, and private interconnects (encrypted with MACsec or IPsec where configured). Apps own TLS between their own components. |
| GR-11 Approved services only | Native: SCP allow-list. | Native: allowed resource types. | Native: restrict resource service usage. | Allow-lists are per service, not per feature, so a risky feature inside an approved service is caught only by other controls. |
| GR-12 Trusted identities and networks only | Native: data perimeter RCPs and SCPs on identity, resource and network conditions, and one RCP per company on its Restricted accounts ([aws/0028](../decisions/aws/0028-company-perimeter.md)), switched on by `enforce_company_perimeter`. | Native per service: private endpoints and public network access disabled by policy; no single perimeter construct, so it's per service. | Native: VPC Service Controls perimeter around customer-data projects. | These are three different boundaries, not one. AWS perimeters depend on condition keys each service supports; Azure has no tenant-wide data perimeter; VPC Service Controls covers supported Google APIs only. None stops a trusted identity misusing its access, and each needs ingress and egress exceptions recorded in policies/exceptions/. |
| GR-13 Approved AI models only | Native on invocation: an SCP denies Bedrock invoke, batch, inference profile and provisioned throughput calls on any model not on the list, which names exact versions, and invocations that don't come through a VPC endpoint. | Native on deployment: Azure Policy denies Foundry and Azure OpenAI deployments of models or SKUs not on the list. Anyone with access to an approved deployment can call it; the AI gateway mediates team access. | Native: the allowed models constraint limits Model Garden models in Vertex AI. The Apigee gateway mediates team access. | Restricting deployment doesn't restrict every invocation path: in Azure an approved deployment can be called directly by anyone with data-plane access, not only through the gateway. Model APIs outside the cloud (a provider's public API) are a network question for GR-12 and egress filtering. None of it governs what an agent does with a model ([ai-agents.md](ai-agents.md)). |
| GR-14 Backups on by tier | Native assignment: an organisation backup policy backs up resources tagged `backup`, by tier, copying to the central vault and Melbourne. | Native assignment for VMs only: DeployIfNotExists enrols VMs tagged `backup-tier`; other services are audited. | Detective: backup plans checked; vending enrols team projects. | Four different things, and only the first is enforced: a policy being assigned, a resource being enrolled (only if tagged and of a supported type), a backup job succeeding (watched through backup job alerts), and the data being recoverable (proven only by restore tests in the DR runbooks). |

### Residual risks and accepted risks

The gaps above are **documented residual risks**: what the design doesn't cover. Writing them down isn't accepting them. An organisation accepts a risk formally through its own risk process, and in this repo that acceptance takes one of two forms:

- A row in its risk register, referenced from the decision record that chose the design.
- An exception in `policies/exceptions/` for a specific scope that breaks a control.

Security engineering reviews the residual risks with the controls each year and raises any that aren't accepted.

## 4. Lifecycle

- New controls start in the Policy Staging area before they go live. How they're trialled depends on whether the cloud has an audit mode for that kind of control:

| Mechanism | Audit mode | How it's trialled | Rollback |
| --- | --- | --- | --- |
| Azure Policy | Yes: `DoNotEnforce` or an Audit effect (`canary-audit`) | Compliance results on existing resources | Set the stage back to `canary-audit` |
| GCP organisation policy | Yes: dry-run spec (`canary-audit`) | Dry-run violations in the policy logs | Set the stage back to `canary-audit` |
| AWS SCP and RCP | No | Attach to the Policy Staging OU first; check the change with IAM Access Analyzer policy validation and the policy simulator, and find existing resources it would affect with Config and CloudTrail queries | Detach from the live OUs, leaving it on Policy Staging |
| GCP IAM deny policy | No | Attach to Policy Staging first; Policy Troubleshooter checks named principals against it, and the audit logs show what it denies there | Remove its attachment from the live folders |
| Pipeline checks (OPA, Checkov) | Not needed | They only run on plans, so a new rule is tried on the sample plans first | Revert the rule |

- Before a control goes live anywhere, the findings for existing resources are cleared or covered by exceptions, and the owning teams are told the date. A deny applies to new changes, so a non-compliant resource left in place stays until it's fixed, and an update to it will fail. That's where a switch-on breaks deploys, so it goes one control and one area at a time, through the pipeline, with the rollback above ready.
- Each control has policy tests, including a deliberately insecure sample that must fail.
- The control mapping to APRA, the ISM, ASD Essentials, ASD's AI guidance and CIS, with each control's location, enforcement, tests, limits and owner, lives in policies/controls/mapping.yaml and is rendered as [control-matrix.md](control-matrix.md).

## 5. Exceptions

An exception lets a named scope break one control for a while. Each one is a YAML file in `policies/exceptions/`, and `scripts/check-exceptions.py` refuses any that isn't:

- **Scoped**: one control and a named scope (account, subscription, project or resource), never a wildcard.
- **Time-bound**: an approval date and an expiry no more than 12 months later. An expired exception fails the policy tests.
- **Traceable**: an issue number, an owner and the approvers (platform and security at least).
- **Revocable**: deleting the file through a pull request ends it, and the next apply removes the exemption.

Done when: every day-one control has code in each cloud, passes its tests, and blocks or flags its insecure sample.
