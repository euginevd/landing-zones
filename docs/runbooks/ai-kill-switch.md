# Runbook: AI kill switch

Use it when an agent misbehaves, is suspected of compromise, or a model is withdrawn. It stops a team's model, agent and tool calls; it doesn't delete anything.

| Cloud | Switch | Where | Effect |
| --- | --- | --- | --- |
| AWS | Add the account ID to `ai_suspended_accounts` | `platform/aws/40-security` | An SCP denies Bedrock and AgentCore invoke calls for every principal but break-glass |
| Azure | Set `suspended = true` on the team in `ai_teams` | `platform/azure/50-network/sydney` | The gateway drops the team's agents from its token check; calls get 401 |
| GCP | Set `suspended = true` on the team in `ai_teams` | `platform/gcp/50-network/<region>` | The team's API product is removed; calls are refused |

1. Open an incident (see incident-response.md) and tell the app owner, who starts their business fallback.
2. Raise the pull request with the switch. It's an emergency change: one platform approver, then apply.
3. If the pipeline is unavailable, break-glass applies the same change; record why.
4. Confirm: invocation logs and gateway metrics show no successful calls from the team after the apply.
5. Preserve evidence: invocation logs, gateway logs and the agent's memory store stay as they are.
6. Reverse with another pull request once the incident lead and app owner agree, after the cause is fixed and the evals cover it.
