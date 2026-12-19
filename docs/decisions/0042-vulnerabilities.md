---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0042. Vulnerabilities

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
