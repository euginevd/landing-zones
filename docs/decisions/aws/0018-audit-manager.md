# 0018. Audit Manager

**Status:** Accepted, 19 December 2026

Supersedes [aws/0017](../aws/0017-manual.md) (Audit Manager fallback).

## Context

AWS closed Audit Manager to new accounts on 30 April 2026, so a new landing zone would fail to apply with it on.

## Decision

`audit_manager` in `platform/aws/40-security` defaults to `false`. Turn it on only in an organisation that set up Audit Manager before AWS closed it. The evidence bucket is created only then, and needs the same group KMS key that is set in Audit Manager before reports are written to it.

With it off, there is no automated evidence report until the Terraform provider supports AWS Assurance. The controls are still checked all the time by the Config conformance packs and Security Hub, and findings can be exported from there.

## Rationale

AWS stopped new accounts from setting up Audit Manager on 30 April 2026 and moved it to maintenance, so a new landing zone would fail to apply. Existing customers can keep using it.

## Implications

- No automated evidence report until the provider supports AWS Assurance.
- Controls are still checked continuously by Config conformance packs and Security Hub.

### Sources

Read 19 December 2026: [Audit Manager availability change](https://docs.aws.amazon.com/audit-manager/latest/userguide/audit-manager-availability-change.html).
