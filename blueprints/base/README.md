# Shared base

What every workload type gets, whichever blueprint the request names. A type's folder adds only its own workload pieces on top.

| Cloud | Account-level part | Workload base |
| --- | --- | --- |
| AWS | `aws/account` (account in its OU, budget, SCPs, contacts, decommission), `aws/access` (read-only permission set) and `aws/firewall` (the app's place on the hub firewall's lists, when its request names approved destinations or asks for on-premises) | `aws/workload`: account baseline (state, OIDC plan and deploy roles, KMS key), backup role and `lz-local` vault, optional private VPC, DR targets and readiness checks (Resilience Hub and recovery point rules), the permissions boundary for app roles, and the team repo |
| Azure | `azure/subscription` (subscription in Corp or Online, VNet from IPAM, deploy identity, budget, agent identities when asked) | `azure/workload`: state storage, backup vaults, DR checks and readiness (a Resiliency in Azure goal and a zone resilience audit), the team repo, and private endpoints in a `snet-pe` subnet for whatever the type asks for |
| GCP | `gcp/project` (project in its folder, Shared VPC subnet, deploy service account, budget, perimeter) | `gcp/workload`: state bucket, Backup and DR vault, patch rings, DR checks, a readiness alert on failed backups and the team repo |

A type calls the workload base as `module "base"` and passes in what differs:

- AWS: `boundary_actions` and `boundary_statements` (what its app roles may use), `platform_role_names` (roles of its own the team must leave alone) and `extra_repo_variables`.
- Azure: `private_network`, `private_endpoints` (name to resource, subresource and DNS zones) and `extra_repo_variables`.
- GCP: `extra_repo_variables`.

Tenants call the account-level part from here and the workload part from the type's folder, at the same pinned commit. Pins from before this layout (`PRE_BASE` in `scripts/vend.py`) still call the account-level parts from `ai-agent/`.

The ai-agent workload parts moved their common pieces here with `moved` blocks, so re-pinning an existing tenant moves state and changes nothing, except that the AWS boundary statement's Sid becomes `WorkloadServicesInThisAccount`.
