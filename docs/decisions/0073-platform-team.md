# 0073. A platform team of about 20

**Status:** Accepted, 22 December 2026

## Context

Three clouds, three companies and on-call could justify a much bigger team, and automation could justify a smaller one.

## Decision

About 20 engineers across platform, SRE, CloudOps and security, working with AI coding agents. Three clouds and an on-call roster need that cover, and the agents take the repeat work rather than the seats.

## Alternatives

- A team per cloud or per company: deeper skills, but three on-call rosters and three ways of doing things.

## Implications

- One team runs all three clouds, so every pattern has to work the same way in each.
- Growth comes from more requests through the same pipeline, not more people.
- Reviewed yearly, or when a fourth company or cloud arrives.
