---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0021. Team tooling

## Context

Product teams already use different infrastructure as code tools.

## Decision

Any infrastructure as code tool, Terraform recommended.

Teams keep the tools they know; guardrails, not tool choice, enforce the rules. Whatever the tool, it deploys only through the team’s pipeline and deploy role and carries the required tags.

## Consequences

- Teams keep their tool; Terraform is recommended.
- Whatever the tool, it deploys only through the team's pipeline and deploy role, with the required tags.
