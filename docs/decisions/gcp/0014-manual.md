# 0014. Manual controls

**Status:** Accepted, 19 December 2026

## Context

Some controls need people, contracts or offline key material by design.

## Decision

Some section 12 and 13 controls are not Terraform:

- The Google agreement and committed use discounts are bought centrally by procurement and FinOps.
- The detailed billing export to `billing_export` is switched on in the Cloud Billing console; the dataset and the cost-centre view are code.
- The issuing CA is activated by signing its CSR with the group's offline root, under two-person control. The Thales EKM certificate and crypto space are set up by key custodians before the restricted key is used.
- DR tests are run by app teams (docs/runbooks/dr-test.md); the code proves the tier's pattern and refuses a critical prod app in one region.

GR-11 (approved services) is enforced from Policy Staging and goes live at the organisation when the owner switches on guardrails; vending already refuses an unapproved API at plan time.

## Rationale

These need people, contracts or offline key material by design, and keep root CA and Thales material out of state.

## Implications

- They stay out of state, which keeps root CA and Thales material out of it.
