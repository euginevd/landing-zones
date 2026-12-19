# 0002. Monorepo

- Status: accepted
- Date: 2026-12-19
- Area: Platform

## Decision

One repo for all clouds

## Why

Shared schema, policy and standards change once, not per cloud (see 2)

## Detail

*A monorepo keeps many related projects in one repository instead of spreading them across many.*

One repo, not one per cloud. Splitting by cloud is common when a separate team owns each cloud; here one platform team runs all three, and the parts that matter most are shared.

- One request schema, one placement policy and one set of standards and guardrails serve all three clouds. Split three ways, a tagging change becomes three pull requests that drift apart.
- An agent gets the whole picture from one clone.
- GitHub as code and Wiz as code are cross-cloud too, so they fit as extra platform folders rather than more repos.

The usual worries are handled in the layout: small state per folder limits blast radius, CODEOWNERS controls who changes what, and the pipeline only runs what changed. If modules ever need their own release cycle, they can split out into their own repo later.
