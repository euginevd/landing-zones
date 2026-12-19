---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: gcp
---

# 0004. Policy testing

## Context

Organisation policies need testing without blocking anything.

## Decision

Organization policies in dry-run on the Policy Staging folder.

Google’s built-in way to test a policy without blocking anything.

## Consequences

- A policy is seen in dry-run before it blocks anything.
