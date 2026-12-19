---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0024. Starting point

## Context

An existing app template (sdlc-template) was available, but its gates suit an app, not a platform repo.

## Decision

Start fresh, borrowing only ideas from sdlc-template.

An app template’s hurdles would slow the build; a platform repo needs its own lighter setup.

## Consequences

- The repo starts fresh and borrows ideas, such as the AGENTS.md layout.
