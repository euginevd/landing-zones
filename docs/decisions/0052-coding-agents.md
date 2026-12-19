---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0052. Coding agents

## Context

Engineers use coding agents either way; unapproved ones can send code offshore with no audit trail.

## Decision

GitHub Copilot as the baseline; Claude Code through Bedrock in Sydney for agentic work; central settings and logging for both.

Engineers use agents either way; approved ones keep code in Australia and leave an audit trail.

## Consequences

- Copilot is the baseline; Claude Code runs through Bedrock in Sydney for agentic work.
- Both have central settings and logging.
