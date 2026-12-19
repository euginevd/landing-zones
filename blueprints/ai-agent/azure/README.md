# ai-agent / azure

Blueprint for an AI agent workload on Azure, in two parts so each runs with one set of credentials:

| Part | Runs as | What it builds |
| --- | --- | --- |
| subscription | platform deploy identity (azapi, Entra) | Entra read-only group, the subscription in Corp or Online from `modules/azure/subscription-vending`: VNet from the IPAM pool connected to the regional hub, team deploy identity trusting only the team repo, Reader for the team, budget alerts at 80% and 100% |
| workload | the team's subscription and GitHub | The team's own state storage, backup vaults with tag-based backup per tier, and the team repo from `templates/team-repo` (Azure starter and OIDC deploy workflow) |

Decommissioning is the `decommission` date on the subscription part; see `modules/azure/subscription-vending`. The AI pieces (Foundry Agent Service, Agent IDs and the AI gateway) are added in step 11.
