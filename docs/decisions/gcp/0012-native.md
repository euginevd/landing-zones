# 0012. Native resources

**Status:** Accepted, 19 December 2026

Supersedes [gcp/0001](../gcp/0001-base.md) (how layers are built).

## Context

Fabric and the foundation blueprints bring their own folder, naming and stage conventions, which clash with the layer order and the group's names.

## Decision

Platform layers 00 to 60 use the `google` provider's own resources, in small modules under `modules/gcp/`. Team projects are vended with Google's project factory module (`terraform-google-modules/project-factory` 18.4.0), wrapped by `modules/gcp/project-vending`, which adds the team subnet, deploy service account and decommission steps.

## Rationale

The Cloud Foundation Toolkit's Fabric and foundation blueprints bring their own folder, naming and stage conventions, which clash with the spec's layer order and the group's names. Native resources keep each layer readable and testable with mocked providers. Vending is where Google's module saves the most work and matches decision 0002, so it's used there.

## Implications

- Each layer stays readable and testable with mocked providers.
- Vending still uses Google's project factory, where it saves the most work.
