# 0004. Security admin

**Status:** Accepted, 19 December 2026

## Context

Each AWS security service needs a delegated administrator.

## Decision

sec-security-tooling as the one delegated admin for every security service, Firewall Manager included.

## Rationale

Follows the AWS Security Reference Architecture; security owns the rules, network owns the pipes.

## Implications

- sec-security-tooling administers every security service, Firewall Manager included.
- Security owns the rules, network owns the pipes.
