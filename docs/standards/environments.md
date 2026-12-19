---
type: standard
owner: Cloud Centre of Excellence
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# Environments standard

| Environment | Code | Who can change it | Customer data | Network | Guardrails |
| --- | --- | --- | --- | --- | --- |
| Sandbox | `sbx` | People, by hand, within a budget | Never | Internet only, no route to the bank | Regions, logging, budget; no write lock |
| Dev | `dev` | Team pipeline only | Never; synthetic data | Corporate, non-prod segment | All day-one controls |
| Test | `test` | Team pipeline only | Masked copies only | Corporate, non-prod segment | All day-one controls |
| Prod | `prod` | Team pipeline only, second reviewer on the team repo | Yes | Corporate, prod segment | All controls, deny mode |

- Prod and non-prod never talk directly (docs/spec/network.md).
- Sandbox accounts expire after 90 days unless renewed, and have a hard budget.
- A new environment for an existing team is a Modify request.

## Enforcement

- The request schema allows only these environment codes, and placement keeps Sandbox off the hub.
- Guardrails apply by OU, management group or folder per environment.
- The prod reviewer is a GitHub environment rule ([GitHub standard](github.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
