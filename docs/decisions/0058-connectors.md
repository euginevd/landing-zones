---
status: accepted
date: 2026-12-19
owner: security engineering
clouds: aws, azure, gcp
---

# 0058. Tool connectors

## Context

Each security and ops tool needs access to every cloud, and hand-made access drifts.

## Decision

Every tool connector comes from `policies/tooling/connectors.yaml`: one identity per tool per cloud, trusted only by that vendor and given read roles (or the narrow write a tool needs, such as Artifactory pushing to a native registry). AWS gets a role in every account through a StackSet with an external ID per vendor; Azure gets the vendor's multi-tenant app with roles at the bank's root management group; GCP gets the vendor's service account with roles at the organisation. Connectors never get Owner, Contributor, editor or organisation admin; the modules refuse them.

Cortex XDR and Qualys agents are installed on every server by Systems Manager Distributor (AWS) and VM Manager from the Artifactory mirror (GCP). On Azure they ship in the approved images and through Azure Arc, with Defender for Servers as the fallback, because Azure has no org-wide package install as code that also covers Arc servers.

`policies/tooling/capabilities.yaml` records where each capability is hooked in per cloud; `scripts/check-capabilities.py` (part of the policy tests) fails if a path goes missing or a required capability isn't built in every cloud.

One catalogue keeps a new tool to one pull request across three clouds, and keeps vendor access reviewable in one file. Vendor IDs in the catalogue are placeholders to replace at onboarding.

## Consequences

- A new tool is one pull request across three clouds.
- Vendor access is reviewable in one file; vendor IDs are placeholders until onboarding.
