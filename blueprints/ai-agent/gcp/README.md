# ai-agent / gcp

Blueprint for an AI agent workload on Google Cloud, in two parts so each runs with one set of credentials:

| Part | Runs as | What it builds |
| --- | --- | --- |
| project | platform deploy service account (and Entra) | Entra read-only group, the project from `modules/gcp/project-vending` in the environment folder: team subnet from the environment's internal range in the Shared VPC, deploy service account trusting only the team repo's environment, Viewer for the team, budget alerts at 80% and 100% |
| workload | the team's deploy service account and GitHub | The team's own state bucket (HSM key, versioned, never public), a Backup and DR vault in Melbourne with a plan per tier, and the team repo from `templates/team-repo` (GCP starter and keyless deploy workflow) |

Decommissioning is the `decommission` date on the project part; see `modules/gcp/project-vending`.
