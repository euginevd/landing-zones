---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws
---

# 0016. AI previews

## Context

Bedrock Gateway and IAM for agents are designed in, but AWS provider 6.75.0 has no resources for them.

## Decision

Bedrock Gateway and IAM for agents are designed in, but AWS provider 6.75.0 has no resources for them yet. Until it does: per-team model access and spend go through each app's application inference profile (tagged to its cost centre), and each agent gets its own IAM role plus an AgentCore workload identity. The org-wide guardrail, approved-models SCP and Agent Registry use resources the provider already has.

Both previews are expected to reach general availability in 2027. The fallbacks give the same audit trail (CloudTrail names the agent's role) and spend split today, and swap out without changing tenants.

## Consequences

- The fallbacks swap out without changing tenants once the provider catches up.
