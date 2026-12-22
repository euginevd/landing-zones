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

## When the budget switches it on (AWS)

At 100% of an account's budget, AWS Budgets attaches the same SCP: by itself in sandbox, dev and test, and in prod only once someone approves the pending action. The team and the cost centre owner get the email.

1. Ask the app owner whether the spend is expected. If it isn't, treat it as an incident and follow the steps above.
2. In prod, the app owner decides whether to approve. Until then the agent keeps running and spending.
3. To start again before the month ends, raise the budget in the request, then reverse the action on the budget in the management account.

## Verify

Invocation logs and gateway metrics show no successful calls from the team after the apply.

## Rollback

Another pull request, once the incident lead and app owner agree, the cause is fixed and the evals cover it.
