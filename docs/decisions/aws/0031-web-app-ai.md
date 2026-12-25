# 0031. AI in web apps

**Status:** Accepted, 25 December 2026

## Context

arch-desk is a web app with an AI assistant inside it. AI came only with the `ai-agent` blueprint, which also builds agent memory, a tool gateway and a policy engine that arch-desk doesn't use. More web apps will want the same.

## Risks

An app calls a model nobody approved, or sends the group's data outside Australia.

## Decision

AI is an optional part of the web app blueprint, off by default. A request switches it on with `webApp: { ai: true }`. There's no separate chatbot blueprint.

- **Models:** Claude only, through Amazon Bedrock. GR-13 still decides the exact versions ([aws/0025](0025-exact-model-versions.md)).
- **Place:** Sydney and Melbourne only. The app's permissions boundary names those two regions, and the request is refused anywhere else.
- **Logs:** every model call goes to the log archive.
- **Cost:** the team makes its own model profiles with enforced cost tags ([aws/0026](0026-team-model-profiles.md)), and AI stops at the account's budget ([aws/0030](0030-ai-spending-cap.md)).

An app whose agents need AgentCore's runtime, memory or tool gateway still uses `ai-agent`.

## Rationale

A chatbot is a web app that calls a model. One switch keeps one blueprint to maintain, and a web app that never asks for AI can't call a model.

## Alternatives

- A chatbot blueprint: a copy of web-app with one part added, and two places to fix everything else.
- Put arch-desk on `ai-agent`: it would get a gateway, memory and policy engine it never calls, and no container cluster.

## Implications

- The [AI agent standard](../../standards/ai-agents.md) applies to a web app with AI on. The parts AgentCore gives an `ai-agent` app, such as session isolation and the tool gateway, are the app's own job here.
- `aiServices` must list `claude` too, so placement checks the model is there.
- The profile tag rules are written in both blueprints. A third user would be the time to share them.
- Built for AWS so far. Azure and Google Cloud refuse the option.

## Review

If a web app needs a model that isn't Claude, or a second cloud needs the option.
