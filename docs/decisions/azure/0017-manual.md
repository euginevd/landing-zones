# 0017. Manual controls

**Status:** Accepted, 19 December 2026

## Context

Some controls need people, contracts or offline key material by design.

## Decision

Some section 13 controls are not Terraform:

- The Microsoft agreement, reservations and savings plans are bought centrally by procurement and FinOps.
- Managed HSM activation (the security domain ceremony) and Thales key import are done by key custodians under two-person control (docs/runbooks/azure-managed-hsm.md). Terraform creates the HSM, then the key exchange key once `hsm_activated` is set.
- DR tests are run by app teams (docs/runbooks/dr-test.md); the code proves the tier's pattern and refuses a critical prod app in one region.

Subscriptions created outside vending land in Decommissioned (hierarchy settings, decision 0012), and the tenant subscription policy blocks moving subscriptions in or out of the tenant except by the vending identity.

## Rationale

These need people, contracts or offline key material by design. Keeping them out of the pipeline keeps the security domain and Thales keys out of state.

## Implications

- They stay out of the pipeline, which keeps the security domain and Thales keys out of state.
