# Azure 60-transitional

Brownfield intake: existing subscriptions come in here and move to Corp or Online once they're ready, following Microsoft's guidance on moving existing environments into ALZ. Spec: docs/spec/azure.md section 10.

## What it builds

| Piece | What it does |
| --- | --- |
| Wave files | `requests/migrations` files with `cloud: azure` list existing subscriptions, their target (Corp or Online) and readiness from Wiz, Defender for Cloud and the IaC adoption report |
| Transitional group | The group's live guardrails are assigned in DoNotEnforce, and `40-security` leaves Transitional out of its enforced root assignments, so teams see findings without being blocked |
| Move | Setting `status: moved` moves the subscription to its target |
| Move check | The move is refused, with each blocker named, until IaC adoption is at least 95%, there are no client secrets, local accounts or critical findings, logs reach the central workspaces, and every exception is in the register and current |

ALZ's own root policies still apply in Transitional. They audit or deploy settings, apart from the classic-resource and unmanaged-disk denies, which an estate worth moving already meets.

## State and regions

One state, tenant-wide.

## By hand

None.

## Done when

A sample existing subscription moves from Transitional to Corp with no policy failures. Tested by `tests/transitional.tftest.hcl`.
