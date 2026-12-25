# 0071. Important apps in Sydney only, for now

**Status:** Accepted, 22 December 2026

Adds to [0008](0008-resilience.md).

## Context

The important tier promises a warm standby in Melbourne. The AML and travel claims agents are important, and use AWS services Melbourne doesn't have yet. Vending built a second region for critical apps only, so the standard, the requests and the code disagreed.

## Decision

The tier keeps its promise. An important prod workload that names a recovery region gets a Melbourne folder, like a critical one. `amla` and `tcla` name none and run in Sydney only, as an accepted risk.

## Alternatives

- Move both apps to the standard tier: matches what's built, but the business impact hasn't changed.
- Build half a standby in Melbourne: costs money every month and can't run the agents.

## Implications

- If all of Sydney is lost, both apps are down until it returns or they're restored in Melbourne without the missing services. Their manual fallbacks carry the work: analysts and claims handlers already make every material decision.
- Backups are still copied to Melbourne.
- The risk is reviewed yearly, and whenever AWS adds a service in Melbourne. Adding `recovery: melbourne` to the request is the whole change on this side.
