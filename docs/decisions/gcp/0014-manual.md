---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: gcp
---

# 0014. Manual controls

## Context

Some controls need people, contracts or offline key material by design.

## Decision

Some section 12 and 13 controls are not Terraform:

- The Google agreement and committed use discounts are bought centrally by procurement and FinOps.
- The detailed billing export to `billing_export` is switched on in the Cloud Billing console; the dataset and the cost-centre view are code.
- The issuing CA is activated by signing its CSR with the bank's offline root, under two-person control. The Thales EKM certificate and crypto space are set up by key custodians before the restricted key is used.
- DR tests are run by app teams (docs/runbooks/dr-test-gcp.md); the code proves the tier's pattern and refuses a critical prod app in one region.

GR-11 (approved services) is enforced from Policy Staging and goes live at the organisation when the owner switches on guardrails; vending already refuses an unapproved API at plan time.

These need people, contracts or offline key material by design, and keep root CA and Thales material out of state.

## Consequences

- They stay out of state, which keeps root CA and Thales material out of it.
