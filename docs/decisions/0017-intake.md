# 0017. Intake

**Status:** Accepted, 19 December 2026

## Context

Teams need one way to ask for, change and retire a cloud environment.

## Decision

ServiceNow catalog items for Create, Modify and Decommission, or a pull request raised by hand.

## Rationale

ServiceNow ([0065](0065-itsm.md)) is the group’s existing front door for requests and approvals; pull requests cover engineers and automation.

## Implications

- ServiceNow catalog items raise a pull request; engineers can also raise one by hand.
- Create, Modify and Decommission all end as a reviewed pull request.
