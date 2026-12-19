# AWS 40-security

Guardrails, security services and backup (docs/spec/aws.md sections 5 and 8).

- Organisation policies of every type, built from `policies/guardrails/aws/`. Day-one controls (GR-01 to GR-09) are attached; phase-two controls (GR-10 to GR-14) start on Policy Staging.
- Control Tower managed controls on Workloads, before the custom ones.
- Security Hub (unified) with Security Hub CSPM (FSBP and CIS), GuardDuty with every protection plan, Inspector, Macie, Detective, IAM Access Analyzer (external and unused access), Config conformance packs for APRA CPS 234 and the Essential Eight. All run from sec-security-tooling.
- Central backup vaults with compliance-mode Vault Lock in each region, a multi-Region key, backup policies by tag, Sydney to Melbourne copies, and the GR-14 Backup Audit Manager framework.

Done when: a console change by a person is blocked outside Sandbox, findings from every account show in Security Hub, and a tagged resource is backed up locally and copied to the central vault (`tests/`).
