# 0042. Vulnerabilities

**Status:** Accepted, 19 December 2026

Partly superseded by [0072](0072-asd-essentials.md): patch reports follow ASD Essentials.

## Context

Auditors expect a server scan and patch report against the Essential Eight.

## Decision

Qualys for server scanning and patch reporting; Tenable as the alternative.

## Rationale

Auditors expect a server scan and patch report against the Essential Eight.

## Alternatives

- Tenable.

## Implications

- The agent is installed on every server through the connector catalogue (0058).
- Auditors get a patch report against the Essential Eight.
