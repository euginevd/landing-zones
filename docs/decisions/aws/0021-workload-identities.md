# 0021. Workload identities

> Supersedes [aws/0016](../aws/0016-ai-previews.md) (who creates AgentCore workload identities).

## Context

The ai-agent blueprint created an IAM role and an AgentCore workload identity for each agent in the request. A workload identity is the name an agent runtime uses to get tokens for outbound calls. It is created, replaced and retired with the runtime, which lives in the team repo, so every new agent or rename needed a landing zone change before the app could ship it. The team's deploy role can already create workload identities in its own account.

## Decision

The landing zone keeps vending one IAM role per agent, `<app>-<env>-agent-<name>`, with its model, memory and tool permissions. The team repo creates each agent's workload identity in its own Terraform, named `<app>-<env>-<name>`, next to the runtime that uses it.

The roles stay here because they carry the permissions: a team pipeline that created its agents' roles could grant itself whatever it liked. A workload identity carries no permissions of its own, so moving it gives the team nothing new to grant.

## Consequences

- Agents and their workload identities ship in one team pull request; only a new IAM role needs a Modify request.
- The blueprint no longer creates workload identities; tenants pick this up when `scripts/vend.py` re-pins it. No account has been applied yet, so nothing live moves. Had one been, the tenant would let go of its identities with `removed` blocks (`destroy = false`) and the team repo would import them.
- CloudTrail still names the agent through its role. The per-agent identity rule in the [AI agent standard](../../standards/ai-agents.md) still holds; the team repo owns that half of it.
- Azure and GCP are unchanged: their agent identities carry permissions, so vending keeps them.

## Alternatives

- Keep both in the landing zone: one source for every agent identity, but each agent change waits on a platform release.
- Move the roles too: the team ships agents alone, but its pipeline would need `iam:CreateRole` and could escalate past GR-09.
