# Cost standard

- Every account, subscription and project gets a budget from its request, with alerts at 80% and 100% of forecast and actual, sent to the owner and the cost centre owner.
- On AWS, AI calls stop when the account reaches 100% of its budget: automatically outside prod, and once a person approves in prod ([decision aws/0030](../decisions/aws/0030-ai-spending-cap.md)).
- Monthly showback by `company`, `cost-centre` and `app-code`, from each cloud's cost export into Apptio Cloudability.
- Firewalls and NAT sit behind per-environment toggles: inspection capacity scales by environment.
- Commitments (Savings Plans, reservations, committed use discounts) are bought centrally and shared.
- Sandbox budgets are hard limits; spend past 100% stops new resources.

## Enforcement

- Budgets and alerts are created at vending from the request's budget.
- Showback runs in Apptio Cloudability ([decision 0054](../decisions/0054-finops.md)).
- Commitments are bought by hand and recorded (decisions aws/0017, azure/0017, gcp/0014).

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
