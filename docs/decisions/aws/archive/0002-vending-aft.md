# 0002. Vending (first version)

**Status:** Superseded by [aws/0015](../0015-vending.md). Decided 19 December 2026

## Context

AWS account vending needed a pattern.

## Decision

Built in this repo, patterned on Account Factory for Terraform (AFT).

## Rationale

AFT needs four repos and its own pipeline; Landing Zone Accelerator is CDK and YAML.

## Alternatives

- Landing Zone Accelerator: CDK and YAML.
- AFT as a dependency: four repos and its own pipeline.

## Implications

- Replaced by aws/0015, which records the detail.
