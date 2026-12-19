---
status: accepted
date: 2026-12-19
owner: platform team
clouds: aws, azure, gcp
---

# 0050. Registry

## Context

Every dependency needs one trusted, scanned and signed source.

## Decision

JFrog Artifactory as the master copy, native registries as caches near clusters; managed Kubernetes per cloud as a blueprint.

One trusted source for every dependency, scanned and signed.

## Consequences

- Clusters pull from a nearby cache, not the internet.
- Every image and package is scanned and signed before use.
