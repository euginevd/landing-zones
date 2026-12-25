# 0016. AI previews

**Status:** Accepted, 19 December 2026

Partly superseded by [aws/0021](../aws/0021-app-roles.md) (team repos create agent roles and AgentCore workload identities, inside a vended boundary) and [aws/0026](../aws/0026-team-model-profiles.md) (teams make their own inference profiles).

## Context

Bedrock Gateway and IAM for agents are designed in, but AWS provider 6.75.0 has no resources for them.

## Decision

Bedrock Gateway and IAM for agents are designed in, but AWS provider 6.75.0 has no resources for them yet. Until it does: per-team model access and spend go through each app's application inference profile (tagged to its cost centre), and each agent gets its own IAM role plus an AgentCore workload identity. The org-wide guardrail, approved-models SCP and Agent Registry use resources the provider already has.

## Rationale

Both previews are expected to reach general availability in 2027. The fallbacks give the same audit trail (CloudTrail names the agent's role) and spend split today, and swap out without changing tenants.

## Implications

- The fallbacks swap out without changing tenants once the provider catches up.
