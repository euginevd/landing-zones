# 0006. Terraform

**Status:** Accepted, 19 December 2026

## Context

The landing zones need one infrastructure as code tool across all three clouds.

## Decision

Terraform, not OpenTofu.

## Rationale

One toolchain across every cloud, the widest provider and module support, vendor support available, and a large hiring pool. OpenTofu stays an easy switch if licensing ever matters.

## Alternatives

- OpenTofu: compatible, but smaller vendor support today.

## Implications

- One toolchain, provider support from every cloud vendor, and a large hiring pool.
- OpenTofu stays an easy switch if licensing ever matters.
