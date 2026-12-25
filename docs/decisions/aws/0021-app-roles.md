# 0021. App roles

**Status:** Accepted, 19 December 2026

Supersedes [aws/0016](../aws/0016-ai-previews.md) (who creates agent roles and AgentCore workload identities).

## Context

The ai-agent blueprint created an IAM role and an AgentCore workload identity for every agent in the request. Both follow the app: they're added, renamed and retired with the agent runtimes in the team repo, so every agent change waited on a landing zone release. The app also needs roles of its own (Lambda, Step Functions, replication, log delivery), but the deploy role has PowerUserAccess, which leaves out IAM, so it couldn't create them. Giving it IAM outright would let a team pipeline grant itself anything.

## Decision

Team repos create their own roles and workload identities, inside a permissions boundary the landing zone vends:

- Each AWS account gets a boundary policy, `<app>-<env>-boundary`, and its ARN as the `PERMISSIONS_BOUNDARY_ARN` repository variable. It allows the services an agent workload uses, only on resources in its own account, plus the approved models. It allows no IAM changes and no `sts:AssumeRole`, and never passes or assumes the platform's roles.
- The deploy role may create, change and delete roles named `<app>-<env>-*` only with that boundary attached. It can't touch the platform's roles (`-deploy`, `-plan`, `-agent-gateway`) or the boundary, or take a boundary off a role.
- `lz-scp-pipeline-only` enforces the same account-wide (GR-05): outside the platform's identity admins, no one creates or changes a role without its account's `*-boundary`, and no one removes or edits a boundary.
- Team repos make roles through the shared [`modules/aws/app-role`](../../../modules/aws/app-role/), pinned to a commit like the blueprints. It names the role, attaches the boundary and refuses another account's. Checkov `CKV_LZ_5` fails a raw `aws_iam_role` in a team repo's pull request, with a message pointing at the module.
- AgentCore workload identities carry no permissions, so team repos create them directly, named `<app>-<env>-<agent>`.

## Rationale

The boundary is the ceiling, the team's own policies are the grant. Teams get roles in the same pull request as the code that uses them, and the platform still decides the most any role can do.

## Alternatives

- Keep agent roles and workload identities in the landing zone: one source for every identity, but each agent change waits on a platform release, and the app's other roles still have nowhere to come from.
- Give the deploy role IAM without a boundary: simplest, but a team pipeline could escalate past every guardrail.
- Move only the workload identities: fixes agent churn, but leaves the app's other roles uncreatable.

## Implications

- Adding or renaming an agent is one team pull request. Only a change to the boundary needs a landing zone change.
- The blueprint no longer creates agent roles or workload identities; tenants pick this up when `scripts/vend.py` re-pins it. No account has been applied yet, so nothing live moves.
- The agents list in the request no longer changes anything in AWS. It still drives Azure and GCP, and the agent inventory.
- CloudTrail still names each agent through its own role, and the per-agent identity rule in the [AI agent standard](../../standards/ai-agents.md) still holds: the team repo now owns it.
- A service the boundary leaves out needs a landing zone change. That's the point, but it's also friction a team will feel.
- Azure and GCP are unchanged: their agent identities are granted roles at vending, and their deploy identities can grant only an approved list.
