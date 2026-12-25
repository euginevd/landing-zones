# 0050. Registry

**Status:** Accepted, 19 December 2026

## Context

Every dependency needs one trusted, scanned and signed source.

## Decision

JFrog Artifactory as the master copy, native registries as caches near clusters; managed Kubernetes per cloud as a blueprint.

## Rationale

One trusted source for every dependency, scanned and signed.

## Implications

- Clusters pull from a nearby cache, not the internet.
- Every image and package is scanned and signed before use.
