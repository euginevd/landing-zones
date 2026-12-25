# 0021. Team tooling

**Status:** Accepted, 19 December 2026

## Context

Product teams already use different infrastructure as code tools.

## Decision

Any infrastructure as code tool, Terraform recommended.

## Rationale

Teams keep the tools they know; guardrails, not tool choice, enforce the rules. Whatever the tool, it deploys only through the team’s pipeline and deploy role and carries the required tags.

## Implications

- Teams keep their tool; Terraform is recommended.
- Whatever the tool, it deploys only through the team's pipeline and deploy role, with the required tags.
