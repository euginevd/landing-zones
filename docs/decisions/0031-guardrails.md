# 0031. Guardrails

## Context

The same control was being described three times, once per cloud.

## Decision

One cloud-neutral catalogue, each control with an ID and a native build per cloud.

Same intent everywhere, and each control maps to APRA once, not three times.

## Consequences

- One catalogue with GR IDs, each built natively per cloud.
- Each control maps to APRA once.
