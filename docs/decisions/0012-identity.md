# 0012. Identity

**Status:** Accepted, 19 December 2026

## Context

People need access to three clouds, granted and removed in one place.

## Decision

Microsoft Entra ID as the single identity provider; the identity team owns the tenant, the landing zone owns cloud access and team groups as code (docs/spec/identity.md).

## Rationale

One place to grant and remove access across all clouds.

## Implications

- The identity team owns the Entra tenant; the landing zone owns cloud access and team groups as code.
- A leaver loses access to every cloud at once.
