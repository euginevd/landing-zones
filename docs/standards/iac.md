---
type: standard
owner: Cloud Platform
status: current
last-reviewed: 2026-12-19
next-review: 2027-12-19
policy: Information Security Policy v3.2
phase: day one
---

# IaC standard

Everything in the cloud is code. People get read-only consoles; only the deploy identity writes (GR-05). Sandbox is the one exception.

## Adoption

IaC adoption is the share of an account's resources that carry the pipeline's `repo` and `commit` tags.

| Estate | Target | Date |
| --- | --- | --- |
| New accounts, subscriptions and projects | 100% | From day one |
| Brownfield, per account, to leave Transitional | 95% | Within two waves of entering |
| Brownfield estate overall | 80% | 31 December 2027 |
| Brownfield estate overall | 95% | 30 June 2028 |

Adoption per account is reported monthly from Wiz and each cloud's inventory.

## Brownfield stages

1. Discover: list every resource; anything without `repo` and `commit` tags is unmanaged.
2. Decide: import, replace with a vended equivalent, or retire, recorded against the migration wave in `requests/migrations/`.
3. Import: Terraform `import` blocks with generated config, into the account's tenant folder.
4. Lock down: at 95%, people move to read-only and the account leaves Transitional.
5. Hold: weekly drift detection plans every folder; a change outside the pipeline raises a finding.

## Tooling

Terraform CLI 1.17.3 in GitHub Actions, exact provider pins, partial backends with the real config supplied at init. Teams may use any IaC tool in their own repos, as long as it deploys through their pipeline and deploy identity and carries the required tags.

## Enforcement

- GR-05 in each cloud keeps people read-only.
- Weekly drift detection plans every folder.
- Adoption is reported monthly from Wiz and each cloud's inventory.

## Exceptions

Exceptions go in the [exceptions register](../../policies/exceptions/README.md): one control, one scope, an owner, platform and security approval, and an expiry within 12 months.
