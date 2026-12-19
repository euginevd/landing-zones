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

A guardrail is only as strong as the layer that enforces it. Three layers are used, and they aren't equal:

- **Native prevention**: the cloud refuses the API call, whoever makes it.
- **Pipeline prevention**: the plan fails its policy tests (OPA, Checkov) before apply. It binds only changes that go through the pipeline.
- **Detection**: a finding is raised after the fact (Config, Azure Policy audit, Security Command Center, Security Hub), and someone has to act on it.

Where a control below relies on the pipeline or detection, it doesn't stop a change made another way, such as by break-glass or a provider-managed process. Each row's gaps are accepted risks, owned by security engineering and reviewed with the controls each year.

| ID | AWS | Azure | GCP | Residual gaps, all clouds |
| --- | --- | --- | --- | --- |
| GR-05 Only the pipeline writes | Native: SCP denies writes to every principal but deploy and break-glass roles. Detection: IAM Access Analyzer for unused and external access. | Native only for people limited to Reader. Inherited Owner or Contributor at a parent scope, Entra privileged roles (Global Administrator can elevate to User Access Administrator), managed identities and service principals all bypass it. Detection: PIM alerts and Defender for Cloud. | Native: IAM deny policy on every folder but Sandbox; deploy service accounts and break-glass exempt. Detection: Policy Analyzer and SCC. | Break-glass and the deploy identities can write by design, so their use is alerted and reviewed. Cloud providers' own service roles aren't bound. Azure relies on PIM and access reviews for privileged roles, not a deny. |
| GR-06 Logs can't be turned off | Native: SCP denies stopping or deleting CloudTrail, Config and log buckets; Object Lock on the archive. | Native: deny on diagnostic setting deletes; immutable archive storage. | Native: locked org sinks and a locked retention bucket. | Protecting the configuration doesn't prove delivery. Each cloud also needs delivery health alerts (no events from an account or subscription for an hour), coverage checks (every account, subscription and project has its trail, diagnostic settings or sink) and integrity checks (CloudTrail digest validation, locked retention). Those are in the SIEM runbooks, not Terraform. |
| GR-07 Required tags | Tag policies enforce allowed values only where a tag is present; required-tag reporting and the pipeline check catch missing tags. | Native: require-tags deny on indexed resource types. Resource types that don't support tags aren't covered. | Pipeline only, plus detection by asset inventory queries. | Resources created by cloud services on a team's behalf (snapshots, managed disks, service-created buckets) may arrive untagged. Asset inventory reports close the gap; they don't prevent it. |
| GR-08 Customer data stays in Australia | Native: SCP limits restricted-class accounts to Sydney and Melbourne. | Native: allowed locations by data class. | Native: resource locations constraint on customer-data folders. | Location rules cover where resources are created, not where data goes. Not covered by location alone: cross-region replication and backup copies, global services (IAM, DNS, CDN, some AI services), AI inference routed to another region (cross-region inference profiles, global model deployments), provider telemetry and support access, and data copied out by an app. Each needs its own control: replication rules, the AI gateway's region pinning, data-transfer monitoring, and contract terms with each provider. |
| GR-09 No long-lived keys | Native: SCP denies creating IAM user access keys. | Native: app management policy refuses new client secrets. | Native: service account key creation disabled. | Preventing new keys doesn't remove old ones. Brownfield accounts are checked at intake (60-transitional blocks a move while keys exist), and existing keys need continuous detection (Security Hub IAM.3 and unused-credential checks, Entra credential reports, SCC user-managed key findings) with a revocation runbook. |
| GR-10 Encryption in transit | Native: RCP and SCP deny non-TLS requests to S3 and other services that support `aws:SecureTransport`, and TLS 1.2 on load balancer listeners. | Native: secure transfer required on storage, minimum TLS on supported services. | Native: TLS policy on load balancers (canary). | Each service enforces transit encryption its own way, and some paths aren't covered by any policy: traffic inside a VPC between instances, database client connections unless the engine requires TLS, and private interconnects (encrypted with MACsec or IPsec where configured). Apps own TLS between their own components. |
| GR-11 Approved services only | Native: SCP allow-list. | Native: allowed resource types. | Native: restrict resource service usage. | Allow-lists are per service, not per feature, so a risky feature inside an approved service is caught only by other controls. |
| GR-12 Trusted identities and networks only | Native: data perimeter RCPs and SCPs on identity, resource and network conditions. | Private endpoints and public network access disabled; no single perimeter construct, so it's per service. | Native: VPC Service Controls perimeter around customer-data projects. | These are three different boundaries, not one. AWS perimeters depend on condition keys each service supports; Azure has no tenant-wide data perimeter; VPC Service Controls covers supported Google APIs only. None stops a trusted identity misusing its access, and each needs ingress and egress exceptions recorded in policies/exceptions/. |

## 4. Lifecycle

- New controls run in audit mode first, in the Policy Staging area, then switch to deny.
- Exceptions are recorded in policies/exceptions/ with an owner and an expiry date.
- Each control has policy tests, including a deliberately insecure sample that must fail.
- The control mapping to APRA, the ISM, the Essential Eight, ASD's AI guidance and CIS, with each control's location, enforcement, tests, limits and owner, lives in policies/controls/mapping.yaml and is rendered as [control-matrix.md](control-matrix.md).

Done when: every day-one control has code in each cloud, passes its tests, and blocks or flags its insecure sample.
