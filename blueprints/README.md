# Blueprints

Bundles of modules for common workloads, one folder per workload type and cloud: `ai-agent/` today. `data-platform/` and `web-app/` are planned, and a request for either is refused until they exist. A request names a blueprint; vending generates a tenant that calls it.

Each blueprint is split into parts (such as `account` and `workload`) so each part runs with one set of credentials. The cloud folder's README explains the parts; each part's README lists its inputs and outputs, generated like the [modules'](../modules/README.md).

Tenants pin blueprints by commit in `scripts/vend.py` (`BLUEPRINT_VERSIONS`), so a blueprint change rolls out team by team: merge the blueprint, then re-pin and regenerate the tenants.
