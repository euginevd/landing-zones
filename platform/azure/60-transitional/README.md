# Azure 60-transitional

Brownfield intake for Azure (docs/spec/azure.md section 10), following Microsoft's guidance on moving existing environments into ALZ.

- Wave files in `requests/migrations` with `cloud: azure` list existing subscriptions, their target (Corp or Online) and readiness from Wiz, Defender for Cloud and the IaC adoption report.
- Each subscription sits in the Transitional management group. The bank's live guardrails are assigned there in DoNotEnforce, and `40-security` leaves Transitional out of its enforced root assignments, so teams see their findings without being blocked.
- Setting `status: moved` moves the subscription to its target. The move is refused, with each blocker named, until IaC adoption is at least 95%, there are no client secrets, local accounts or critical findings, logs reach the central workspaces, and every exception is in the register and current.

ALZ's own root policies still apply in Transitional; they audit or deploy settings, apart from the classic-resource and unmanaged-disk denies, which an estate worth moving already meets.
