---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0057. Crypto readiness

## Context

ASD guidance is to stop traditional asymmetric cryptography by 2030, and banks hold long-lived data.

## Decision

Crypto inventory, TLS 1.3 with hybrid post-quantum key exchange where supported, and a dated transition plan.

ASD guidance is to stop traditional asymmetric cryptography by 2030, and banks hold long-lived data.

## Consequences

- Long-lived data gets post-quantum protection first.
- The transition plan has dates the bank can be held to.
