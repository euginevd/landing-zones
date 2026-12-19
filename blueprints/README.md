# Blueprints

Bundles of modules for common workloads, one folder per workload type and cloud: `ai-agent/` today; `data-platform/` and `web-app/` are planned, and a request for either is refused until they exist. A request names a blueprint; vending generates a tenant that calls it. Tenants pin a blueprint by Git tag (`blueprints-vX.Y.Z`), so a blueprint change rolls out team by team.
