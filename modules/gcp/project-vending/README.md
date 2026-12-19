# gcp/project-vending

One team project from a request (docs/spec/gcp.md section 9), on Google's project factory module.

- The project in its environment folder, with billing, the eight labels plus `backup-tier`, no default network, the default service account disabled, a lien, essential contacts, and a budget alerting at 80% and 100%.
- A team subnet allocated from the environment's reserved range in the region, attached through Shared VPC.
- A deploy service account that trusts only the team repo's environment through Workload Identity Federation. It can manage the project but grant only approved roles, and joins `cld-pipelines` so GR-05 lets it write.
- Viewer for the team's Entra group.

Decommissioning, from the `decommission` date: the project moves to Decommissioned, leaves the Shared VPC, people and the deploy SA lose access, and the lien comes off. After `hold_days` the plan deletes the project; Google keeps it recoverable for 30 more days.
