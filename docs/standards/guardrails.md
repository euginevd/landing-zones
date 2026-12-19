# Guardrails standard


*A guardrail is an automatic rule that blocks or flags anything outside policy, such as a resource in an unapproved region.*

## 1. Approach

Each control is written once, given an ID and mapped to APRA, the Essential Eight, CIS and the ISM. Each control then has a native build in each cloud. The intent stays the same everywhere; only the how differs. A new control gets its ID here before any cloud code is written.

## 2. Catalogue

Preventive controls block the action; detective controls flag it.

| ID | Control | Type | Phase | AWS | Azure | GCP |
| --- | --- | --- | --- | --- | --- | --- |
| GR-01 | Allowed regions only | Preventive | Day one | SCP region deny | Allowed locations policy | Resource locations constraint |
| GR-02 | No direct internet | Preventive | Day one | VPC Block Public Access and an SCP on internet gateways | Deny public IPs policy | No external IPs constraint |
| GR-03 | No public storage | Preventive | Day one | S3 Block Public Access | Deny public blob access | Public access prevention |
| GR-04 | Encryption with bank-owned keys | Detective | Day one | KMS keys, checked by Config | Customer-managed key policy | CMEK-only services constraint |
| GR-05 | Only the pipeline writes | Preventive | Day one | SCP allowing deploy and break-glass roles only | People on Reader only | IAM deny policy |
| GR-06 | Logs can’t be turned off | Preventive | Day one | SCP protecting CloudTrail and Config | Diagnostic settings enforced, deletes denied | Locked org log sinks |
| GR-07 | Required tags | Preventive | Day one | Tag policy | Require-tags policy | Labels checked in the pipeline |
| GR-08 | Customer data stays in Australia | Preventive | Day one | SCP on restricted-class accounts | Allowed locations by data class | Resource locations by folder |
| GR-09 | No long-lived keys | Preventive | Day one | SCP denying IAM user access keys | No client secrets on app registrations | Service account key creation disabled |
| GR-10 | Encryption in transit | Preventive | Phase two | RCP and SCP TLS conditions | Secure transfer required | TLS policy on load balancers |
| GR-11 | Approved services only | Preventive | Phase two | SCP allow-list | Allowed resource types policy | Restrict resource service usage constraint |
| GR-12 | Trusted identities and networks only | Preventive | Phase two | Data perimeter RCPs and SCPs | Private endpoints and network rules | VPC Service Controls |
| GR-13 | Approved AI models only | Preventive | Phase two | SCP model allow-list, Bedrock policies | Allowed models policy | Allowed models organization policy |
| GR-14 | Backups on by tier | Detective | Phase two | Backup policies | Azure Policy for backup | Backup plans checked |

## 3. Lifecycle

- New controls run in audit mode first, in the Policy Staging area, then switch to deny.
- Exceptions are recorded in policies/exceptions/ with an owner and an expiry date.
- Each control has policy tests, including a deliberately insecure sample that must fail.
- The control mapping to APRA, the Essential Eight, CIS and the ISM lives alongside, in policies/controls/.

Done when: every day-one control has code in each cloud, passes its tests, and blocks or flags its insecure sample.
