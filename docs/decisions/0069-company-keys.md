# 0069. Company keys

**Status:** Accepted, 19 December 2026

Partly supersedes [0046](0046-hsm.md) (one key area for all restricted data).

## Context

Restricted data in each cloud used one area in the group's key hardware. Revoking it to cut off one company would have cut off every company.

## Decision

Each company has its own area, so its keys can be revoked alone.

- **AWS:** each external key store uses its company's own proxy path (`/<company>/kms/xks/v1`), credential and keys. The module refuses a path or key from another company's area.
- **Azure:** one Managed HSM, with a key exchange key per company. Each company's custodians get rights on that company's keys only, key by key.
- **Google Cloud:** one crypto space, external key connection, key ring and key per company.

## Alternatives

- A Managed HSM per company: separates the administrators too, but each one bills by the hour whether it's used or not. Worth another look if a company needs its own administrators.
- Separate physical HSMs: more hardware in two data centres for the same ability to revoke.

## Implications

- Custodians hold one ceremony per company.
- In Azure the HSM itself is shared, so its administrators can still reach every company's keys. They work under two-person control.
- A new company needs its area set up on CipherTrust Manager before its first Restricted workload.
