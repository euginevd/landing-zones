---
type: runbook
owner: security operations, with the platform team
status: current
last-reviewed: 2026-12-19
---

# AI kill switch

| | |
| --- | --- |
| Use when | An agent misbehaves or is suspected of compromise, or a model is withdrawn |
| Who | The incident lead decides; one platform approver merges |
| Effect | Stops a team's model, agent and tool calls. Deletes nothing |

| Cloud | Switch | Where | Effect |
| --- | --- | --- | --- |
| AWS | Add the account ID to `ai_suspended_accounts` | `platform/aws/40-security` | An SCP denies Bedrock and AgentCore invoke calls for every principal but break-glass |
| Azure | Set `suspended = true` on the team in `ai_teams` | `platform/azure/50-network/sydney` | The gateway drops the team's agents from its token check; calls get 401 |
| GCP | Set `suspended = true` on the team in `ai_teams` | `platform/gcp/50-network/<region>` | The team's API product is removed; calls are refused |

## Steps

1. Open an incident ([incident response](incident-response.md)) and tell the app owner, who starts their business fallback.
2. Raise the pull request with the switch. It's an emergency change: one platform approver, then apply.
3. If the pipeline is unavailable, break-glass applies the same change. Record why.
4. Preserve evidence: invocation logs, gateway logs and the agent's memory store stay as they are.

## Verify

Invocation logs and gateway metrics show no successful calls from the team after the apply.

## Rollback

Another pull request, once the incident lead and app owner agree, the cause is fixed and the evals cover it.
