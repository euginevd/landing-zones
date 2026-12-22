# 0010. Data perimeter

## Context

Customer data must not leave the group's projects.

## Decision

VPC Service Controls around projects that hold customer data.

Google’s main control against data leaving the group’s projects.

## Consequences

- Calls to Google APIs from outside the perimeter are refused for those projects.
- Vending adds confidential and restricted projects to the perimeter.
