# Migrations

One file per brownfield wave (`wave-NN.yaml`, schema `requests/schemas/migration.v1.json`). The adoption report refreshes each account's readiness; the platform team changes `status` to `moved` when it's ready, and the 60-transitional layer refuses the move if any check fails.

## Entry, promotion and exit

- **Entry.** An account, subscription or project joins a wave in `invited`. It lands in Transitional, which has detective guardrails only, so nothing it runs breaks on arrival. Organisation-level logging (the AWS organisation trail, GCP org sinks, Azure's policy-deployed diagnostic settings) picks it up once it's in the organisation, and `logsCentral` confirms it.
- **Remediating.** The adoption report fills `readiness`. Every non-zero count or `false` is a named blocker: IaC adoption under the threshold, long-lived keys, local users, critical findings, logs not central, public exposures, ranges that overlap the IP plan, and resources outside approved regions. Static credentials and privileged local identities are removed, not just recorded. Keys and certificates it already uses are re-encrypted under group keys or recorded as exceptions, and backup coverage is checked against its tier.
- **Promotion.** `status: moved` moves it into its target area. The 60-transitional layer refuses the move while any blocker remains. Exceptions listed on the entry must exist in the register and be in date; they record accepted gaps but don't waive a blocker.
- **Quarantine.** An account found compromised or badly non-compliant stays in Transitional with `status: remediating`. Security limits its owners' access as the incident-response runbook for that cloud directs.
- **Rollback.** Set `status` back to `remediating` and apply: it returns to Transitional and its detective-only controls. Do this when enforced guardrails break something the team can't fix quickly, and raise the fix as an exception or a remediation item.
- **Exit.** A wave is done when every entry is `moved` or decommissioned. Transitional should be empty between waves.
