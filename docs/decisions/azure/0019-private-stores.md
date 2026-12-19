---
status: accepted
date: 2026-12-19
owner: platform team
clouds: azure
---

# 0019. Private platform stores

## Context

Platform stores had public access off and no private way in, so not even the pipeline could reach them.

## Decision

Each region has a small management network, connected to the hub. It holds private endpoints for the Terraform state, log archive, forensics and cost accounts and the platform key vaults, and a subnet for the pipeline's runners. Azure jobs in `plan` and `apply` run on the runner named in the `LZ_AZURE_RUNNER` repository variable.

For the first build only, `setup_ips` lets named public addresses through the firewalls of the state account and the vaults that Terraform writes to. It goes back to empty once the endpoints work.

These stores had public access turned off and no private way in, so nothing could have read the state or created the keys, including the pipeline. GitHub's shared runners have no fixed address to allow, so the runners need to sit inside the network.

The first build has to start from outside, because the endpoints depend on a network that Terraform itself builds. One address for a short time is easier to review than shared keys or an open firewall.

Runners inside the network must never serve a public repo, where anyone can open a pull request. The workflows fall back to GitHub's shared runners there.

## Consequences

- Runners sit inside the network and never serve a public repo.
- The first build uses named addresses for a short time, then they're removed.
