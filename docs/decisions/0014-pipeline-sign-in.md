# 0014. Pipeline sign-in

- Status: accepted
- Date: 2026-12-19
- Area: Access

## Decision

GitHub Actions signs in through OpenID Connect (OIDC), with no stored secrets

## Why

Nothing long-lived to leak or rotate
