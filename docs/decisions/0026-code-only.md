# 0026. Deploy target

**Status:** Accepted, 19 December 2026

## Context

The repo is a public reference, and nobody should need cloud accounts to test it.

## Decision

Code only: validated and tested with mocked providers, never applied to a real cloud.

## Rationale

A public reference anyone can clone and test for free; a bank adds its own backends and credentials to deploy.

## Implications

- Everything is validated and tested with mocked providers, never applied.
- A bank adds its own backends and credentials to deploy it.
