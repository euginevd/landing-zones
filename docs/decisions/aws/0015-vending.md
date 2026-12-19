# 0015. Account vending without AFT

- Status: accepted
- Date: 2026-12-19
- Area: AWS

## Decision

Vending is built in this repo: Organizations creates the account straight into a Control Tower registered OU, and automatic enrolment (a landing zone setting since November 2025) baselines it on arrival. Account Factory for Terraform (AFT) 1.25.0 was the reference for the account request shape, the customisation stages and the account-level pipeline roles, but it isn't a dependency.

## Why

One request format and one pipeline across AWS, Azure and GCP, no extra AFT accounts or CodePipeline to run, and tenants stay plain Terraform with pinned blueprints. The provider has no setting for automatic enrolment, so it's switched on once in the landing zone settings (docs/runbooks/aws-first-deploy.md).
