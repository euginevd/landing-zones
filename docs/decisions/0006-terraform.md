---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0006. Terraform

## Context

The landing zones need one infrastructure as code tool across all three clouds.

## Decision

Terraform, not OpenTofu.

One toolchain across every cloud, the widest provider and module support, vendor support available, and a large hiring pool. OpenTofu stays an easy switch if licensing ever matters.

## Consequences

- One toolchain, provider support from every cloud vendor, and a large hiring pool.
- OpenTofu stays an easy switch if licensing ever matters.

## Alternatives

- OpenTofu: compatible, but smaller vendor support today.
