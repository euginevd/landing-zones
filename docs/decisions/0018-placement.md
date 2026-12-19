---
status: accepted
date: 2026-12-19
owner: cloud centre of excellence
clouds: aws, azure, gcp
---

# 0018. Placement

## Context

Teams would otherwise pick a cloud by preference, not by policy, regulation or contracts.

## Decision

The cloud workload placement standard recommends the cloud and region; the platform team approves.

Placement follows policy, regulation and cloud agreements, not personal preference.

The cloud workload placement standard reads a request, recommends a cloud and region, and explains why. The platform team approves or overrides it, and any override reason is recorded on the pull request. The rules live in requests/placement/ and change by pull request like any other code.

### Inputs

From the request form: data classification, whether it holds customer data, criticality tier, preferred region, workload type, tech stack, AI services needed, dependencies on existing systems, and budget.

### Rules

Applied in order. Hard rules rule a cloud or region out, gates add sign-offs, and preferences then pick among what’s left.

1. Customer data: Australian customer data can only go to Sydney or Melbourne.
2. Service availability: the services and AI models asked for must exist in the chosen region.
3. Resilience: critical workloads need an in-country recovery region in the same cloud.
4. Material arrangements: a critical workload on a material service provider needs risk sign-off and a tested exit plan before go-live (APRA CPS 230).
5. Regulator notice: a new material arrangement is flagged so risk can notify APRA.
6. Dependencies: a workload that talks heavily to an existing system goes to that system’s cloud.
7. Concentration: if one cloud already holds more critical workloads than the risk team’s limit, the next-best cloud is recommended.
8. Best fit: Azure for Microsoft-stack and Azure OpenAI workloads, GCP for data and analytics, AWS for everything else.
9. Commitments: where two clouds tie, the one with unused committed spend wins.

### Output

A comment on the pull request with the recommended cloud and region, the rules that decided it, and any clouds ruled out and why.

### Ownership

- Owner: the Cloud Centre of Excellence maintains it.
- Approval: the architecture review board approves changes, with risk consulted.
- Where it lives: the standard in docs/standards/placement.md, the rules as code in requests/placement/.
- Changes: by pull request, reviewed yearly and whenever a cloud contract or risk limit changes.

## Consequences

- Every request gets a recommended cloud and region with reasons.
- Overrides are allowed but the reason is recorded.
