---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws
supersedes: aws/0002
---

# 0015. Vending

> Supersedes [aws/0002](../aws/0002-vending-aft.md).

## Context

AWS needs account vending that fits one request format across three clouds.

## Decision

Vending is built in this repo: Organizations creates the account straight into a Control Tower registered OU, and automatic enrolment (a landing zone setting since November 2025) baselines it on arrival. Account Factory for Terraform (AFT) 1.25.0 was the reference for the account request shape, the customisation stages and the account-level pipeline roles, but it isn't a dependency.

One request format and one pipeline across AWS, Azure and GCP, no extra AFT accounts or CodePipeline to run, and tenants stay plain Terraform with pinned blueprints. The provider has no setting for automatic enrolment, so it's switched on once in the landing zone settings (docs/runbooks/aws-first-deploy.md).

## Consequences

- No extra AFT accounts or CodePipeline to run; tenants stay plain Terraform.
- Automatic enrolment is switched on once by hand (docs/runbooks/aws-first-deploy.md).

## Alternatives

- AFT as a dependency (aws/0002).
