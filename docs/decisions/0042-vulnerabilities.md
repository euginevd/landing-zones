# 0042. Vulnerabilities

> Partly superseded by [0072](0072-asd-essentials.md): patch reports follow ASD Essentials.

## Context

Auditors expect a server scan and patch report against the Essential Eight.

## Decision

Qualys for server scanning and patch reporting; Tenable as the alternative.

Auditors expect a server scan and patch report against the Essential Eight.

## Consequences

- The agent is installed on every server through the connector catalogue (0058).
- Auditors get a patch report against the Essential Eight.

## Alternatives

- Tenable.
