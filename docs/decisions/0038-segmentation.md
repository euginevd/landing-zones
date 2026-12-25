# 0038. Segmentation

**Status:** Accepted, 19 December 2026

## Context

Hybrid and brownfield servers need one segmentation policy across on-premises and cloud.

## Decision

Illumio in phase two for hybrid and brownfield servers; Akamai Guardicore as the alternative.

## Rationale

One policy across on-premises and cloud; cloud-native workloads already segment with security groups as code.

## Alternatives

- Akamai Guardicore.

## Implications

- Not built in phase one; the connector is defined in policies/tooling.
- Cloud-native workloads keep using security groups as code.
