# 0004. Regions

**Status:** Accepted, 19 December 2026

## Context

Australian customer data must stay in Australia, critical workloads need an in-country recovery site, and the group has Asian operations.

## Decision

Sydney, Melbourne, Singapore.

## Rationale

Customer data stays in Australia, Melbourne is the in-country recovery site, Singapore serves Asian operations.

## Implications

- Placement only allows Sydney or Melbourne for Australian customer data.
- Regional layers have a folder per region, so a new region is a new folder.
