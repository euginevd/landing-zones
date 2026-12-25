# AI agent standard

The landing zone gives AI agent workloads their foundations and hard boundaries. It isn't an AI application framework: what an agent does, which decisions it may take and when a person approves them belong to the app owner. This standard sets the line between the two, so nothing falls between them. It follows ASD's *Careful adoption of agentic AI services* (2026) and *Deploying AI systems securely* (2024).

## Responsibility contract

| # | Contract | Platform provides | App owner is responsible for | AWS | Azure | GCP |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Separate workload and agent identities | A deploy identity for the pipeline and one identity per agent, never shared, never with keys (GR-09) | Giving each agent only the permissions its task needs | A permissions boundary and `modules/aws/app-role`; the team repo makes each agent's IAM role and AgentCore workload identity inside it | Entra agent identity per agent | Agent Engine agent identity per agent |
| 2 | Approved models, tools and MCP servers | The approved model list (GR-13) and a tool gateway that exposes only registered tools | Choosing which approved models and tools each agent uses, and registering its MCP servers with the platform | SCP model allow-list; AgentCore Gateway (MCP) per app | Allowed models policy; models only through APIM | Allowed models org policy; Agent Gateways |
| 3 | Controlled network paths | Model and tool calls over private endpoints only, through the shared AI gateway on Azure and GCP; no direct internet (GR-02, GR-12) | Not adding other egress paths | Bedrock VPC endpoints required by SCP | Private endpoints, public access off | PSC endpoints, VPC Service Controls |
| 4 | Execution isolation | Managed agent runtimes that isolate each session | Keeping state and secrets out of prompts and memory it doesn't need | AgentCore Runtime | Foundry Agent Service in the team's subscription | Agent Engine in the team's project |
| 5 | Token, cost and execution limits | A budget with alerts for every team, and per-team token limits at the gateway on Azure and GCP | Per-agent step, time and tool-call limits inside the app | Application inference profile per app and model, made by the team repo with enforced cost tags; AI calls stop at 100% of the account's budget | APIM `llm-token-limit` per team, budgets | Apigee token quota per team, budgets |
| 6 | Agent audit telemetry | Model invocation logs, gateway logs and identity logs to the locked log archive and SIEM | Logging each agent decision and tool call with a trace ID | Bedrock invocation logging, CloudTrail | APIM diagnostics, token metrics, Entra sign-ins | Apigee analytics, Cloud Audit Logs |
| 7 | Emergency revocation | A kill switch per team that stops model, agent and tool calls in minutes ([runbook](../runbooks/ai-kill-switch.md)) | A way to stop or drain its own agents, and a fallback for the business process | `ai_suspended_accounts` in 40-security: deny SCP | `suspended` on the team in `ai_teams`: gateway refuses its agents | `suspended` on the team in `ai_teams`: API product removed |
| 8 | Security evaluation before deploy | A deploy workflow that won't deploy unless `evals/run.sh` passes | Writing and maintaining the evals (injection, tool misuse, leakage, escalation, regression), and [red teaming](../runbooks/ai-red-team.md) before release | Team repo deploy workflow | Team repo deploy workflow | Team repo deploy workflow |
| 9 | Human approval and business authorisation | Nothing: the platform can't know which decisions need a person | Deciding which actions need a person, building that approval into the app and recording it | App | App | App |

Content filtering (Bedrock Guardrails, Azure AI Content Safety, Model Armor) runs on every call at the platform level, but it's a backstop, not a substitute for the app's own checks.

## Rules

- A new agent gets its identity through a Modify request, not by hand. On AWS the team repo creates its role and workload identity in code, inside the vended boundary.
- An agent never uses the deploy identity, and the deploy identity never calls a model.
- A tool or MCP server is registered with the platform before an agent can reach it; an unregistered one isn't reachable through the gateway.
- The kill switch is tested on each team at least once a year, in non-production, by the drill in the [runbook](../runbooks/ai-kill-switch.md#yearly-drill).

## AI in a web app

A web app with AI switched on ([aws/0031](../decisions/aws/0031-web-app-ai.md)) follows this standard too. It gets the approved models, private paths, call logs, budget stop and kill switch. It has no AgentCore, so keeping sessions apart (contract 4) and limiting which tools its agents reach (contract 2) are the app's own job.

## AI data

Prompts, answers, agent memory, embeddings and evaluation sets are data like any other, so the [four classes](data-classification.md) apply. *An embedding is a list of numbers that stands for a piece of text, so an agent can search by meaning.*

- **Class:** each takes the highest class of whatever went into it. An embedding of a claim is `restricted`, because the claim is.
- **Location:** `restricted` ones are processed and kept in Sydney and Melbourne, along with any logs and traces that contain them.
- **Training:** providers don't use the group's content to improve their models. The platform sets the opt-out for everyone.
- **Memory:** short-term by default, never shared between teams, and it can be cleared for one customer.
- **Retention:** each app sets how long it keeps them. When a source record is deleted, its embeddings go too.
- **Evaluation sets:** synthetic or masked outside prod.

Done when: every agent workload has its own identities, reaches models and tools only over the private paths above, has a working kill switch, and can't deploy without passing evals.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
