# ai-agent / gcp

Blueprint for an AI agent workload on Google Cloud, in two parts so each runs with one set of credentials:
The `project` part and the common workload pieces (state, backup, DR, repo) come from the shared base in [`blueprints/base/gcp`](../../base/README.md), which every workload type uses. The workload part here adds only the AI pieces.


| Part | Runs as | What it builds |
| --- | --- | --- |
| project | platform deploy service account (and Entra) | Entra read-only group, the project from `modules/gcp/project-vending` in the environment folder: team subnet from the environment's internal range in the Shared VPC, deploy service account trusting only the team repo's environment, Viewer for the team, budget alerts at 80% and 100%. Confidential and restricted projects join the customer data VPC Service Controls perimeter |
| workload | the team's deploy service account and GitHub | The team's own state bucket (HSM key, versioned, never public), a Backup and DR vault in Melbourne with a plan per tier, and the team repo from `templates/team-repo` (GCP starter and keyless deploy workflow). With `agents` set: the agents on Agent Runtime with their own Agent Identity, on an HSM key, behind both Agent Gateways, calling models only through the platform AI gateway |

Decommissioning is the `decommission` date on the project part; see `modules/gcp/project-vending`.

## Models

Teams don't call Vertex AI directly. The shared gateway (`platform/gcp/50-network/sydney/ai.tf`, `modules/gcp/ai-gateway`) checks the caller's Google identity, screens prompts and responses with Model Armor, applies the team's token quota and calls a regional endpoint in Sydney or Melbourne. To give a team access, add it to `ai_teams` with models from the GR-13 list. `vertexai.allowedModels` refuses any other model anywhere in the organisation, and the plan refuses one in `agents.models` first.
