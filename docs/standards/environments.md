---
policy: Information Security Policy v3.2
owner: Cloud Centre of Excellence
reviewed: 2026-12-19
next-review: 2027-12-19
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
