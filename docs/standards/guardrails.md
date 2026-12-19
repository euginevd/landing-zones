# Guardrails standard


*A guardrail is an automatic rule that blocks or flags anything outside policy, such as a resource in an unapproved region.*

## 1. Approach

Each control is written once, given an ID and mapped to APRA, the Essential Eight, CIS and the ISM. Each control then has a native build in each cloud. The intent stays the same everywhere; only the how differs. A new control gets its ID here before any cloud code is written.

## 2. Catalogue

Preventive controls block the action; detective controls flag it. The type is the strongest layer a control has in at least one cloud; section 3 says which layer holds in each cloud and what each control doesn't cover.

| ID | Control | Type | Phase | AWS | Azure | GCP |
| --- | --- | --- | --- | --- | --- | --- |
| GR-01 | Allowed regions only | Preventive | Day one | SCP region deny | Allowed locations policy | Resource locations constraint |
| GR-02 | No direct internet | Preventive | Day one | VPC Block Public Access and an SCP on internet gateways | Deny public IPs policy | No external IPs constraint |
| GR-03 | No public storage | Preventive | Day one | S3 Block Public Access | Deny public blob access | Public access prevention |
| GR-04 | Encryption with bank-owned keys | Detective | Day one | KMS keys, checked by Config | Customer-managed key policy | CMEK-only services constraint |
| GR-05 | Only the pipeline writes | Preventive | Day one | SCP allowing deploy and break-glass roles only | People on Reader only | IAM deny policy |
| GR-06 | Logs can’t be turned off | Preventive | Day one | SCP protecting CloudTrail and Config | Diagnostic settings enforced, deletes denied | Locked org log sinks |
| GR-07 | Required tags | Preventive and detective | Day one | Tag policy, required-tag reporting and the pipeline check | Require-tags policy | Labels checked in the pipeline |
| GR-08 | Customer data stays in Australia | Preventive | Day one | SCP on restricted-class accounts | Allowed locations by data class | Resource locations by folder |
| GR-09 | No long-lived keys | Preventive | Day one | SCP denying IAM user access keys | No client secrets on app registrations | Service account key creation disabled |
| GR-10 | Encryption in transit | Preventive | Phase two | RCP and SCP TLS conditions | Secure transfer required | TLS policy on load balancers |
| GR-11 | Approved services only | Preventive | Phase two | SCP allow-list | Allowed resource types policy | Restrict resource service usage constraint |
| GR-12 | Trusted identities and networks only | Preventive | Phase two | Data perimeter RCPs and SCPs | Private endpoints and network rules | VPC Service Controls |
| GR-13 | Approved AI models only | Preventive | Phase two | SCP model allow-list, Bedrock policies | Allowed models policy | Allowed models organization policy |
| GR-14 | Backups on by tier | Detective | Phase two | Backup policies | Azure Policy for backup | Backup plans checked |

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
| GR-02 No direct internet | Native: VPC Block Public Access (bidirectional, covers IPv6), SCP on internet and egress-only gateways and Elastic IPs outside infra-network. Pipeline. | Native: deny public IPs (IPv4 and IPv6). Pipeline. | Native: no external IPv4 or IPv6 on VMs and VPCs, internal-only protocol forwarding, no public Cloud SQL. Pipeline. | Managed services with their own public endpoints are GR-12's job, not GR-02's. The edge and network accounts are excluded so ingress can work. |
| GR-03 No public storage | Native: S3 Block Public Access by org policy. Pipeline. | Native: deny public blob access. Pipeline. | Native: public access prevention and uniform bucket access. Pipeline. | Pre-signed URLs and SAS tokens can still share objects. They're short-lived and logged, not prevented. |
| GR-04 Encryption with bank-owned keys | Detective: Config rules. Pipeline. | Native: customer-managed key policies. Pipeline. | Native: CMEK-only services constraint on the listed services. Pipeline. | AWS can't deny a create without a CMK across every service, so it's detective there. Services without customer-managed key support use provider keys and need an exception. |
| GR-05 Only the pipeline writes | Native: SCP denies writes to every principal but deploy and break-glass roles. Detection: IAM Access Analyzer for unused and external access. | Native only for people limited to Reader. Inherited Owner or Contributor at a parent scope, Entra privileged roles (Global Administrator can elevate to User Access Administrator), managed identities and service principals all bypass it. Detection: PIM alerts and Defender for Cloud. | Native: IAM deny policy on every folder but Sandbox; deploy service accounts and break-glass exempt. Detection: Policy Analyzer and SCC. | Break-glass and the deploy identities can write by design, so their use is alerted and reviewed. In AWS the deploy and plan roles, break-glass and the OIDC providers are protected from changes by anyone but the platform deploy role and break-glass. In Azure and GCP the team deploy identities can grant only an approved list of roles (an Azure role assignment condition, a GCP IAM condition), never Owner or IAM admin, though they can still grant those approved roles inside their own scope. Cloud providers' own service roles aren't bound. Azure relies on PIM and access reviews for privileged roles, not a deny. |
| GR-06 Logs can't be turned off | Native: SCP denies stopping or deleting CloudTrail, Config and log buckets; Object Lock on the archive. | Native: deny on diagnostic setting deletes; immutable archive storage. | Native: locked org sinks and a locked retention bucket. | Protecting the configuration doesn't prove delivery. Each cloud also needs delivery health alerts (no events from an account or subscription for an hour), coverage checks (every account, subscription and project has its trail, diagnostic settings or sink) and integrity checks (CloudTrail digest validation, locked retention). Those checks are in [log-delivery-health.md](../runbooks/log-delivery-health.md), not Terraform. |
| GR-07 Required tags | Tag policies enforce allowed values only where a tag is present; required-tag reporting and the pipeline check catch missing tags. | Native: require-tags deny on indexed resource types. Resource types that don't support tags aren't covered. | Pipeline only, plus detection by asset inventory queries. | Resources created by cloud services on a team's behalf (snapshots, managed disks, service-created buckets) may arrive untagged. Asset inventory reports close the gap; they don't prevent it. |
| GR-08 Customer data stays in Australia | Native: SCP limits restricted-class accounts to Sydney and Melbourne. | Native: allowed locations by data class. | Native: resource locations constraint on customer-data folders. | Location rules cover where resources are created, not where data goes. Not covered by location alone: cross-region replication and backup copies, global services (IAM, DNS, CDN, some AI services), AI inference routed to another region (cross-region inference profiles, global model deployments), provider telemetry and support access, and data copied out by an app. Each needs its own control: replication rules, the AI gateway's region pinning, data-transfer monitoring, and contract terms with each provider. |
| GR-09 No long-lived keys | Native: SCP denies creating IAM user access keys. | Native: app management policy refuses new client secrets. | Native: service account key creation disabled. | Preventing new keys doesn't remove old ones. Brownfield accounts are checked at intake (60-transitional blocks a move while keys exist), and existing keys need continuous detection (Security Hub IAM.3 and unused-credential checks, Entra credential reports, SCC user-managed key findings) with a revocation runbook. |
| GR-10 Encryption in transit | Native: RCP and SCP deny non-TLS requests to S3 and other services that support `aws:SecureTransport`, and TLS 1.2 on load balancer listeners. | Native: secure transfer required on storage, minimum TLS on supported services. | Native: TLS policy on load balancers (canary). | Each service enforces transit encryption its own way, and some paths aren't covered by any policy: traffic inside a VPC between instances, database client connections unless the engine requires TLS, and private interconnects (encrypted with MACsec or IPsec where configured). Apps own TLS between their own components. |
| GR-11 Approved services only | Native: SCP allow-list. | Native: allowed resource types. | Native: restrict resource service usage. | Allow-lists are per service, not per feature, so a risky feature inside an approved service is caught only by other controls. |
| GR-12 Trusted identities and networks only | Native: data perimeter RCPs and SCPs on identity, resource and network conditions. | Native per service: private endpoints and public network access disabled by policy; no single perimeter construct, so it's per service. | Native: VPC Service Controls perimeter around customer-data projects. | These are three different boundaries, not one. AWS perimeters depend on condition keys each service supports; Azure has no tenant-wide data perimeter; VPC Service Controls covers supported Google APIs only. None stops a trusted identity misusing its access, and each needs ingress and egress exceptions recorded in policies/exceptions/. |
| GR-13 Approved AI models only | Native: SCP model allow-list and Bedrock policies. Pipeline. | Native: allowed models policy, plus the AI gateway. Pipeline. | Native: allowed models constraint, plus the AI gateway. Pipeline. | Governs which models are reachable, not what an agent does with them (see [ai-agents.md](ai-agents.md)). Cross-region inference can route a request outside Australia unless the gateway pins the region. |
| GR-14 Backups on by tier | Native: backup policies by tag. | Native: backup policy assignments by tag. | Detective: backup plans checked. Procedural: restore tests. | Proves backups are configured, not that restores work. Restores are procedural and proven only by the DR runbooks. A resource without the backup tag isn't covered. |

### Residual risks and accepted risks

The gaps above are **documented residual risks**: what the design doesn't cover. Writing them down isn't accepting them. A bank accepts a risk formally through its own risk process, and in this repo that acceptance takes one of two forms:

- A row in its risk register, referenced from the decision record that chose the design.
- An exception in `policies/exceptions/` for a specific scope that breaks a control.

Security engineering reviews the residual risks with the controls each year and raises any that aren't accepted.

## 4. Lifecycle

- New controls run in audit mode first, in the Policy Staging area, then switch to deny.
- Before a control moves from audit to deny anywhere, the audit findings for existing resources are cleared or covered by exceptions, and the owning teams are told the date. Deny applies to new changes, so a non-compliant resource left in place stays until it's fixed, and an update to it will fail. That's where a switch-on breaks deploys, so it goes one control and one area at a time, with a rollback: move the attachment back to audit through the pipeline.
- Each control has policy tests, including a deliberately insecure sample that must fail.
- The control mapping to APRA, the ISM, the Essential Eight, ASD's AI guidance and CIS, with each control's location, enforcement, tests, limits and owner, lives in policies/controls/mapping.yaml and is rendered as [control-matrix.md](control-matrix.md).

## 5. Exceptions

An exception lets a named scope break one control for a while. Each one is a YAML file in `policies/exceptions/`, and `scripts/check-exceptions.py` refuses any that isn't:

- **Scoped**: one control and a named scope (account, subscription, project or resource), never a wildcard.
- **Time-bound**: an approval date and an expiry no more than 12 months later. An expired exception fails the policy tests.
- **Traceable**: an issue number, an owner and the approvers (platform and security at least).
- **Revocable**: deleting the file through a pull request ends it, and the next apply removes the exemption.

Done when: every day-one control has code in each cloud, passes its tests, and blocks or flags its insecure sample.
