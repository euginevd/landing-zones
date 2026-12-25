# 0025. Models approved by exact version

**Status:** Accepted, 19 December 2026

Partly supersedes [aws/0023](../aws/0023-agent-gateway-policy-and-traces.md) (which models are on the approved list).

## Context

GR-13 on AWS approved models by pattern: `anthropic.claude-*`, `amazon.titan-embed-*` and any `au.*` profile. That let in every past and future version, and any vendor's model once it had an Australian profile. A new version could reach prod with no one deciding it should.

## Decision

`approved_model_arns` in `platform/aws/40-security` names each model by its exact version:

- Claude Haiku 5.5, Sonnet 5.5 and Opus 5.5, through their `au.` profiles, which route between Sydney and Melbourne only.
- Titan Text Embeddings V2, called directly in Sydney.

The variable refuses a wildcard in a model or `au.` profile. `application-inference-profile/*` stays open, because AWS gives those profiles random IDs and also checks the call against the model behind them.

A new version is a pull request to this list, with the vendor's retirement date and data residency checked first.

## Alternatives

- A pattern per model family, such as `anthropic.claude-sonnet-5*`: fewer edits, but it still approves versions nobody has looked at.

## Implications

- A team can't move to a new version until it's approved here. Old and new sit side by side on the list while teams move, then the old one comes off.
- Sonnet 5.6 isn't on the list. On 25 December 2026, [Amazon's model card](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-anthropic-claude-sonnet-5-6.html) offered it from Sydney and Melbourne through global routing only, which can send data outside Australia. It can be added once it has an `au.` profile.
- The Opus judge from aws/0023 stays approved, as Opus 5.5.
- Before this is applied, check the model invocation logs for calls to any other version. They'd be refused.
- Rollback: revert the pull request and apply 40-security.
