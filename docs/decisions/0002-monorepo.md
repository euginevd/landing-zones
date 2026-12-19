---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0002. Monorepo

## Context

One platform team runs three clouds that share a request schema, placement policy, standards and guardrails.

## Decision

One repo for all clouds.

- One request schema, one placement policy and one set of standards and guardrails serve all three clouds. Split three ways, a tagging change becomes three pull requests that drift apart.
- An agent gets the whole picture from one clone.
- GitHub as code and Wiz as code are cross-cloud too, so they fit as extra platform folders rather than more repos.

## Consequences

- A cross-cloud change is one pull request.
- Blast radius is limited by small state per folder, CODEOWNERS and running only what changed.
- Modules can split into their own repo later if they need their own release cycle.

## Alternatives

- One repo per cloud: common when each cloud has its own team, but shared parts would drift.
