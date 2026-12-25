# 0010. Data perimeter

**Status:** Accepted, 19 December 2026

## Context

Customer data must not leave the group's projects.

## Decision

VPC Service Controls around projects that hold customer data.

## Rationale

Google’s main control against data leaving the group’s projects.

## Implications

- Calls to Google APIs from outside the perimeter are refused for those projects.
- Vending adds confidential and restricted projects to the perimeter.
