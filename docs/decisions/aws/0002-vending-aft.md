---
status: superseded
date: 2026-12-19
owner: platform team
clouds: aws
superseded-by: aws/0015
---

# 0002. Vending (first version)

> Superseded by [aws/0015](../aws/0015-vending.md).

## Context

AWS account vending needed a pattern.

## Decision

Built in this repo, patterned on Account Factory for Terraform (AFT).

AFT needs four repos and its own pipeline; Landing Zone Accelerator is CDK and YAML.

## Consequences

- Replaced by aws/0015, which records the detail.

## Alternatives

- Landing Zone Accelerator: CDK and YAML.
- AFT as a dependency: four repos and its own pipeline.
