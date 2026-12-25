# Placement standard

The cloud workload placement standard reads a request, recommends a cloud and region, and explains why. The platform team approves or overrides it, and an override reason is recorded on the pull request. The rules are code in `requests/placement/` and change by pull request.

## Inputs

From the request: data classification, whether it holds customer data, criticality, preferred region, workload type, tech stack, AI services needed, dependencies on existing systems, and budget.

## Rules, in order

Hard rules rule a cloud or region out, gates add sign-offs, preferences pick among what's left.

1. Customer data: Australian customer data, and any confidential or restricted data, only in Sydney or Melbourne, recovery copy included.
2. Service availability: the services and AI models asked for must exist in the chosen region.
3. Resilience: critical workloads must name a recovery region, different from the primary, and the cloud must have one in-country.
4. Material arrangements: a critical workload on a material service provider needs risk sign-off and a tested exit plan (APRA CPS 230).
5. Regulator notice: a new material arrangement is flagged so risk can notify APRA.
6. Dependencies: a workload that talks heavily to an existing system goes to that system's cloud.
7. Concentration: if one cloud already holds more critical workloads than the risk limit, the next-best cloud is recommended.
8. Best fit: Azure for Microsoft-stack and Azure OpenAI workloads, GCP for data and analytics, AWS for everything else.
9. Commitments: where two clouds tie, the one with unused committed spend wins.

The platform team can place a workload against the recommendation only with an `overrideReason`, and never on a cloud that rules 1 to 3 rule out. `scripts/vend.py generate` refuses either, and refuses a request whose file isn't named after its app or whose app another request already uses.

## Network

A request that asks for a VPC (`network.vpc: true`) is refused on any cloud but AWS, which is the only one with network vending so far, and for Sandbox, which isn't attached to the hub. Teams without a `network` block aren't affected.

A request with an approved way out (`network.internet: approved`) needs the network team and security engineering to sign off, and the comment on the pull request names the destinations ([aws/0033](../decisions/aws/0033-approved-egress.md)).

## Output

A pull request comment with the recommended cloud and region, the rules that decided it, and the clouds ruled out and why.

## Ownership

The Cloud Centre of Excellence maintains it; the architecture review board approves changes with risk consulted. Reviewed yearly and whenever a cloud contract or risk limit changes.

## Enforcement

- The rules are code in `requests/placement/` (OPA), with tests.
- `scripts/vend.py generate` refuses a placement the rules rule out, or an override with no reason.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
