---
type: runbook
owner: CloudOps, with security engineering
status: current
last-reviewed: 2026-12-19
---

# Rogue AWS accounts

| | |
| --- | --- |
| Use when | Finance, expense checks or a Wiz scan find an AWS account outside the organisation that's paid by the bank or holds its data |
| Who | CloudOps with security engineering |

## Steps

1. Identify the owner and what runs in it. Freeze new spend with the owner's agreement.
2. Invite it into the organisation. Once accepted, it lands in Transitional.
3. Add it to the next wave in `requests/migrations/` with status `invited`, then follow the brownfield path ([delivery spec](../spec/delivery.md#brownfield-intake)).
4. If the data or workload can't be justified, migrate what's needed, then close it with a Decommission request.

## Verify

The account appears in the Transitional OU, in the organisation trail and in the Config aggregator.
