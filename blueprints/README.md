# Blueprints

Bundles of modules for common workloads, one folder per workload type and cloud: `ai-agent/`, `data-platform/` and `web-app/`. A request names a type; vending generates a tenant that calls it. A type can be vended only once `scripts/vend.py` pins it.

Every type sits on the same [shared base](base/README.md): the account-level parts (`account`, `access` and, when asked for, `firewall` on AWS, `subscription` on Azure, `project` on GCP) and a workload base with state, backup, DR, the team repo and, on AWS, the network and permissions boundary. A type's own folder holds only its workload part, which calls the base and adds the type's pieces.

Each blueprint is split into parts (such as `account` and `workload`) so each part runs with one set of credentials. The cloud folder's README explains the parts; each part's README lists its inputs and outputs, generated like the [modules'](../modules/README.md).

Tenants pin blueprints by commit in `scripts/vend.py` (`BLUEPRINT_VERSIONS`), so a blueprint change rolls out team by team: merge the blueprint, then re-pin and regenerate the tenants.
