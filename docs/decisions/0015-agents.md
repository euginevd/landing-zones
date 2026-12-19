---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0015. AI agents

## Context

Engineers work with coding agents, and their changes need the same review and audit trail as people's.

## Decision

Every engineer works with an agent; agents use their own GitHub identity, open pull requests, never merge or touch prod.

Faster delivery with the same review and audit trail as people.

## Consequences

- Agents have their own GitHub identity, open pull requests, and never merge or touch prod.
