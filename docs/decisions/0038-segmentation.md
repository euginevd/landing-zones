---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0038. Segmentation

## Context

Hybrid and brownfield servers need one segmentation policy across on-premises and cloud.

## Decision

Illumio in phase two for hybrid and brownfield servers; Akamai Guardicore as the alternative.

One policy across on-premises and cloud; cloud-native workloads already segment with security groups as code.

## Consequences

- Not built in phase one; the connector is defined in policies/tooling.
- Cloud-native workloads keep using security groups as code.

## Alternatives

- Akamai Guardicore.
