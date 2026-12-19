---
status: accepted
date: 2026-12-19
owner: cloud centre of excellence
clouds: aws, azure, gcp
---

# 0004. Regions

## Context

Australian customer data must stay in Australia, critical workloads need an in-country recovery site, and the bank has Asian operations.

## Decision

Sydney, Melbourne, Singapore.

Customer data stays in Australia, Melbourne is the in-country recovery site, Singapore serves Asian operations.

## Consequences

- Placement only allows Sydney or Melbourne for Australian customer data.
- Regional layers have a folder per region, so a new region is a new folder.
