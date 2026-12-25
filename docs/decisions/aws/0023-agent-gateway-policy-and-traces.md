# 0023. Gateway policy engine, Transaction Search and evaluation judges

**Status:** Accepted, 19 December 2026

Builds on [aws/0021](../aws/0021-app-roles.md) (team repos own their roles) and [aws/0022](../aws/0022-role-guardrails.md) (role guardrails). Partly superseded by [aws/0025](../aws/0025-exact-model-versions.md) (models approved by exact version).

## Context

The first team on the ai-agent blueprint (amla) adds AgentCore Policy at its tool gateway and AgentCore Evaluations on live traffic. Three things it needs sit with the landing zone, because the landing zone owns the gateway, the account and GR-13:

- A Cedar policy engine attached to the vended gateway. The team writes the policies; who may detach the engine or relax it shouldn't be the team.
- CloudWatch Transaction Search, so agent spans reach `aws/spans`. AgentCore Observability and online evaluation both read it. It's an account and region setting, not an app one.
- Models for the judges. The team's own judge runs on Opus through the `au.` profile. AgentCore Evaluations calls it as the team's evaluation role, from the service rather than from the VPC, so `GR13BedrockOnlyThroughEndpoints` refuses it: an assumed service role isn't `aws:ViaAWSService`. AWS's built-in judges run on a model AWS picks, inside the service, with no call in the account for GR-13 to see.

## Decision

The workload part of the AWS ai-agent blueprint, in every region folder:

- Creates a policy engine `<app>_<env>_<region>_tools_policy`, encrypted with the account key, and attaches it to the tools gateway. Prod enforces from its first apply; dev and test log denials only until the team has checked them, then a tenant sets `gateway_policy_mode = "ENFORCE"`. The amla team repo refuses to plan prod without an enforcing engine (its decision 0081).
- Gives the gateway role `GetPolicyEngine`, `AuthorizeAction` and `PartiallyAuthorizeActions` on the account's tools engines and gateways.
- Denies the deploy role `UpdateGateway`, `DeleteGateway`, `UpdatePolicyEngine` and `DeletePolicyEngine` on them. PowerUserAccess already lets it write policies into the engine and targets onto the gateway, which is all a team repo needs.
- Turns on Transaction Search: a log resource policy that lets only this account's X-Ray write to `aws/spans` and `/aws/application-signals/data`, the trace segment destination set to CloudWatch Logs, and the `Default` indexing rule at `trace_index_percent` (1% by default, the free share). Every span lands in `aws/spans` whatever the indexed share.

In `lz-scp-ai`, `GR13BedrockOnlyThroughEndpoints` no longer applies to roles named `*-evaluations`. `GR13ApprovedModelsOnly` still does, and the Opus judge is already on the list (the `au.` profiles and `anthropic.claude-*` in Sydney and Melbourne), so nothing is added to it.

## Alternatives

- Let the team repo create and attach the engine: fewer landing zone changes, but the team could detach the engine or leave it in `LOG_ONLY` with no one noticing.
- Exempt every app role from the endpoint rule for services: simpler, but it would let an agent call models from outside the VPC too.
- Leave the endpoint rule as it is and give up custom judges: online evaluation would only have AWS's built-in judges, which GR-13 can't govern anyway.

## Implications

- Cedar is enforced outside the team's code, in front of any check in its tools Lambda, in prod from the start, and in dev and test once a tenant switches. Until then denials there are only logged.
- Spans carry prompts and answers, so `aws/spans` holds customer data in prod. It stays in the account and region, under the log group's default retention; a retention rule for it is a follow-up.
- Any role named `<app>-<env>-*-evaluations` can call an approved model without a VPC endpoint. The boundary still caps it to approved models in its own account, and the team owns the role's trust policy, which should name only `bedrock-agentcore.amazonaws.com`. A role-name exemption is weaker than a condition key; AWS offers none that marks a call made by a service with an assumed role.
- Built-in judges are outside GR-13. From Sydney, AgentCore Evaluations routes them through its Asia Pacific geography (Tokyo, Seoul, Osaka, Mumbai, Hyderabad, Singapore, Sydney, Melbourne). For restricted data that's a data-residency call for the team's model risk owner before prod scores live traffic with them.
- Rollback: pass `gateway_policy_mode = "LOG_ONLY"` for the tenant (vending has no request field for it yet); drop the `ArnNotLike` condition from `lz-scp-ai`. Turning off Transaction Search means setting the destination back to `XRay`.
