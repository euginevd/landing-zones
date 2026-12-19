---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0017. Intake

## Context

Teams need one way to ask for, change and retire a cloud environment.

## Decision

ServiceNow catalog items for Create, Modify and Decommission, or a pull request raised by hand.

ServiceNow is the bank’s existing front door for requests and approvals; pull requests cover engineers and automation.

## Consequences

- ServiceNow catalog items raise a pull request; engineers can also raise one by hand.
- Create, Modify and Decommission all end as a reviewed pull request.
