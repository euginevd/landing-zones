# AWS 40-security

Guardrails, security services, backup and operations. Spec: docs/spec/aws.md sections 5, 8, 11 and 12.

## What it builds

| File | What it does |
| --- | --- |
| `org_policies.tf` | Organisation policies of every type, built from `policies/guardrails/aws/`. GR-01 to GR-09 are attached on day one; GR-10 to GR-14 start on Policy Staging. Control Tower managed controls go on Workloads first |
| `security_services.tf` | Security Hub (unified) with Security Hub CSPM (FSBP and CIS), GuardDuty with every protection plan, Inspector, Macie, Detective, IAM Access Analyzer, and Config conformance packs for APRA CPS 234 and the Essential Eight. All run from sec-security-tooling |
| `backup.tf` | Central backup vaults with compliance-mode Vault Lock per region, a multi-Region key, backup policies by tag, Sydney to Melbourne copies, and the GR-14 Backup Audit Manager framework |
| `break_glass_alarms.tf` | An event bus per region that emails the security team when the break-glass role is used |
| `ai.tf` | The org-wide Bedrock guardrail and the agent registry in infra-ai-platform |
| `operations.tf` | Session Manager and patching org-wide, audit evidence, Private CA and quotas |
| `tooling.tf` | Vendor connector roles and server agents, from `policies/tooling/connectors.yaml` |

## State and regions

One state. Services run in every allowed region from the delegated admin account.

## By hand

None.

## Done when

A console change by a person is blocked outside Sandbox, findings from every account show in Security Hub, and a tagged resource is backed up locally and copied to the central vault. Tested by `tests/security.tftest.hcl`.
