# 0007. Network testing

**Status:** Accepted, 19 December 2026

## Context

Network changes need testing before prod.

## Decision

Non-prod Cloud WAN segment, no separate non-prod network account.

## Rationale

A copy of the network is expensive and drifts.

## Alternatives

- A separate non-prod network account: expensive, and it drifts.

## Implications

- A non-prod Cloud WAN segment.
