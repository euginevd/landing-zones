# 0012. Native resources for platform layers, project factory for vending

- Status: accepted
- Date: 2026-12-19
- Area: GCP

## Decision

Platform layers 00 to 60 use the `google` provider's own resources, in small modules under `modules/gcp/`. Team projects are vended with Google's project factory module (`terraform-google-modules/project-factory` 18.4.0), wrapped by `modules/gcp/project-vending`, which adds the team subnet, deploy service account and decommission steps.

## Why

The Cloud Foundation Toolkit's Fabric and foundation blueprints bring their own folder, naming and stage conventions, which clash with the spec's layer order and the bank's names. Native resources keep each layer readable and testable with mocked providers. Vending is where Google's module saves the most work and matches decision 0002, so it's used there.
