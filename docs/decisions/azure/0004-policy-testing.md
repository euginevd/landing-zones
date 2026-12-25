# 0004. Policy testing

**Status:** Accepted, 19 December 2026

## Context

Azure Policy changes need testing before they reach real subscriptions.

## Decision

Canary copy of the hierarchy in the same tenant.

## Rationale

Microsoft’s recommended way to test policy before it reaches real subscriptions.

## Implications

- Policy changes are tried on the canary before they reach real subscriptions.
