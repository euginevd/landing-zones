# AWS 40-security

Guardrails, security services, backup and operations. Spec: docs/spec/aws.md sections 5, 8, 11 and 12.

## What it builds

| File | What it does |
| --- | --- |
| `org_policies.tf` | Organisation policies of every type, built from `policies/guardrails/aws/`. GR-01 to GR-09 are attached on day one; GR-10 to GR-14 start on Policy Staging. The company perimeters are built from the approved requests, so apply this layer after vending a Restricted account. Control Tower managed controls go on Workloads first |
| `security_services.tf` | Security Hub (unified) with Security Hub CSPM (FSBP and CIS), GuardDuty with every protection plan, Inspector, Macie, Detective, IAM Access Analyzer, and Config conformance packs for APRA CPS 234 and ASD Essentials. All run from sec-security-tooling. With `guardduty_export`, GuardDuty exports findings to each region's log archive bucket under `guardduty/`, where Sentinel's AWS S3 connector reads them (decision 0040) |
| `backup.tf` | Central backup vaults with compliance-mode Vault Lock per region, a multi-Region key, backup policies by tag, Sydney to Melbourne copies, and the GR-14 Backup Audit Manager framework |
| `airgap.tf` | A logically air-gapped vault in Melbourne for tier-critical copies, tied to the multi-party approval team (`mpa_approval_team_arn`), so restoring from it or detaching the team needs approvers. The team itself is made by hand in the recovery organisation |
| `recovery.tf` | The clean recovery vault `lz-recovery` in sec-recovery, Melbourne, fed only by the central vault account, and the `lz-recovery-restore` role AWS Backup restores with. The `lz-scp-recovery-isolation` SCP (no exemptions) keeps the account off every network and the internet (decision 0078) |
| `break_glass_alarms.tf` | An event bus per region that emails the security team when the break-glass role is used |
| `ai.tf` | The org-wide Bedrock guardrail and the agent registry in infra-ai-platform |
| `budget_action.tf` | The role AWS Budgets uses to put the AI kill switch on an account that has spent its budget |
| `operations.tf` | Session Manager and patching org-wide, audit evidence, Private CA, quotas, and the evidence store in sec-forensics with its custody signing key and a trail of every read |
| `tooling.tf` | Vendor connector roles and server agents, from `policies/tooling/connectors.yaml` |

## State and regions

One state. Services run in every allowed region from the delegated admin account.

## By hand

None.

## Done when

A console change by a person is blocked outside Sandbox, findings from every account show in Security Hub, and a tagged resource is backed up locally and copied to the central vault. Tested by `tests/security.tftest.hcl`.
