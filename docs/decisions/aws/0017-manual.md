---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws
superseded-by: aws/0018 (Audit Manager fallback)
---

# 0017. Manual controls

> Partly superseded by [aws/0018](../aws/0018-audit-manager.md) (Audit Manager fallback).

## Context

Some controls are commercial agreements or one-off orders with no API.

## Decision

Enterprise Support, Savings Plans (bought centrally in org-management and shared across the org), AWS Security Incident Response membership, Direct Connect orders and AWS Interconnect - multicloud are set up by hand, once, and recorded here and in the runbooks. AWS Assurance replaces Audit Manager as the evidence source once the provider supports it. Route 53 record set protection uses CloudFormation until the provider has a native resource.

They are commercial agreements or one-off orders with no API in AWS provider 6.75.0, or no API at all. Everything with an API is in code.

## Consequences

- They're set up by hand, once, and recorded in the runbooks.
- Everything with an API is in code.
