# 0068. Company code

**Status:** Accepted, 19 December 2026

Partly supersedes [0060](0060-appcode.md) (six mandatory tags). Partly superseded by [0085](0085-group-apps.md) (a request can name `group`).

## Context

More than one company in the group runs apps on the landing zone. Nothing on an account said which one owned it, so nobody could list, report on or limit one company's accounts.

## Decision

Every request carries `spec.company` and `spec.businessCapability`, both from the app's CMDB record. A request without them is refused.

- The company is one of a fixed list in the request schema: `bank`, `travel` or `health`. The platform layers read the list from there, so it's kept once. The platform's own resources use `group`, which can't be requested.
- `company` becomes the seventh mandatory tag and a cost category in the billing account.
- The business capability isn't a tag. Reports reach it through the app code, like the readable name.

## Alternatives

- Work the company out from the cost centre: no new field, but cost centres move between companies and nobody would notice.
- One organisation per company: the strongest split, but three sets of guardrails, networks and security tooling to run.

## Implications

- Spend, accounts and findings split by company.
- The network, data perimeter and key decisions ([aws/0027](aws/0027-inspect-inside-segments.md), [aws/0028](aws/0028-company-perimeter.md), [0069](0069-company-keys.md)) build on it.
- Tenants pin their blueprint, so the tag reached them when they were re-pinned. From then on, the plan check, the clouds' required-tag policies and the verify step all refuse a resource without `company`.
- A new company is one line in the schema and its own key area.
