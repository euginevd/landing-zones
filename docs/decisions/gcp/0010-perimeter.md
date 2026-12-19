---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: gcp
---

# 0010. Data perimeter

## Context

Customer data must not leave the bank's projects.

## Decision

VPC Service Controls around projects that hold customer data.

Google’s main control against data leaving the bank’s projects.

## Consequences

- Calls to Google APIs from outside the perimeter are refused for those projects.
- Vending adds confidential and restricted projects to the perimeter.
