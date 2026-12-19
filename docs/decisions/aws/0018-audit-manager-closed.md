# 0018. Audit Manager is off unless the bank already uses it

- Status: accepted
- Date: 2026-12-19
- Area: AWS
- Supersedes: Audit Manager as the fallback for evidence in 0017

## Decision

`audit_manager` in `platform/aws/40-security` defaults to `false`. Turn it on only in an organisation that set up Audit Manager before AWS closed it. The evidence bucket is created only then, and needs the same bank KMS key that is set in Audit Manager before reports are written to it.

## Why

AWS stopped new accounts from setting up Audit Manager on 30 April 2026 and moved it to maintenance, so a new landing zone would fail to apply. Existing customers can keep using it.

With it off, there is no automated evidence report until the Terraform provider supports AWS Assurance. The controls are still checked all the time by the Config conformance packs and Security Hub, and findings can be exported from there.

Source, read 19 December 2026: [Audit Manager availability change](https://docs.aws.amazon.com/audit-manager/latest/userguide/audit-manager-availability-change.html).
