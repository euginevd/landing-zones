# 0030. AI stops at the account's budget

**Status:** Accepted, 19 December 2026

## Context

An account had a budget with alerts and nothing that stopped spending. A model loop can spend a month's money in hours. The ask was a cap on each model profile, but AWS has none: a Bedrock profile splits the cost and can't limit it.

## Decision

At 100% of an account's monthly budget, AWS Budgets puts the AI kill switch SCP (GR-13) on the account. Model, agent and tool calls stop. Nothing is deleted, and the rest of the app keeps running.

- **Sandbox, dev and test:** automatic.
- **Prod:** AWS Budgets asks, and a person approves. A budget line alone never stops a business process.
- **One role, one policy.** `lz-budget-action` can be used only by AWS Budgets and can attach only the kill switch.
- The cap lifts when the new month starts, or when the budget goes up and the action is reversed.

## Alternatives

- [The Bedrock block in AWS Budgets](https://docs.aws.amazon.com/cost-management/latest/userguide/budgets-action-block-bedrock.html) (December 2026): AWS manages the SCP, and it counts Bedrock spend only. Terraform can't create it yet, and it doesn't stop AgentCore or ask before it acts. Look again when the provider supports it.
- A gateway that counts tokens: what Azure and Google Cloud do here. AWS moves to its own when Terraform supports it ([aws/0016](0016-ai-previews.md)).

## Implications

- Spend on anything in the account counts, not only AI. AI is the part that can run away, so it's the part that stops.
- AWS cost data lags, so an account can pass its cap before the calls stop. The app's own limit on steps and tokens per run is the fast control ([AI agent standard](../../standards/ai-agents.md), contract 5).
- Each model's spend still shows on its own through its profile's tags ([aws/0026](0026-team-model-profiles.md)).
- Rollback: set `ai_cap` to null in the account blueprint.
