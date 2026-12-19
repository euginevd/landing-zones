---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws
---

# 0004. Security admin

## Context

Each AWS security service needs a delegated administrator.

## Decision

sec-security-tooling as the one delegated admin for every security service, Firewall Manager included.

Follows the AWS Security Reference Architecture; security owns the rules, network owns the pipes.

## Consequences

- sec-security-tooling administers every security service, Firewall Manager included.
- Security owns the rules, network owns the pipes.
