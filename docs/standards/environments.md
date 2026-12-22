# Environments standard

| Environment | Code | Who can change it | Customer data | Network | Guardrails |
| --- | --- | --- | --- | --- | --- |
| Sandbox | `sbx` | People, by hand, within a budget | Never | Internet only, no route to the group | Regions, logging, budget; no write lock |
| Dev | `dev` | Team pipeline only | Never; synthetic data | Corporate, non-prod segment | All day-one controls |
| Test | `test` | Team pipeline only | Masked copies only | Corporate, non-prod segment | All day-one controls |
| Prod | `prod` | Team pipeline only, second reviewer on the team repo | Yes | Corporate, prod segment | All controls, deny mode |

- Prod and non-prod never talk directly (docs/spec/network.md).
- Sandbox accounts expire after 90 days unless renewed, and have a hard budget.
- A new environment for an existing team is a Modify request.

## Enforcement

- The request schema allows only these environment codes, and placement keeps Sandbox off the hub.
- A request with `sbx` must carry `spec.sandboxExpires`, at most 90 days ahead. Vending refuses a past date or one further out; renewal is a Modify request with a new date.
- `scripts/check-sandboxes.py` lists sandboxes due within 14 days and past their date. The daily `sandbox-expiry` workflow (off until switched on) warns the team, then opens a pull request that adds `sbx` to the request's `decommission` block. The budget stays hard throughout.
- Guardrails apply by OU, management group or folder per environment.
- The prod reviewer is a GitHub environment rule ([GitHub standard](github.md)).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
