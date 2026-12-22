# ai-agent / azure

Blueprint for an AI agent workload on Azure, in two parts so each runs with one set of credentials:
The `subscription` part and the common workload pieces (state, backup, DR, repo) come from the shared base in [`blueprints/base/azure`](../../base/README.md), which every workload type uses. The workload part here adds only the AI pieces.


| Part | Runs as | What it builds |
| --- | --- | --- |
| subscription | platform deploy identity (azapi, Entra, Graph) | Entra read-only group (and operator group as agent sponsors), the subscription in Corp or Online from `modules/azure/subscription-vending`: VNet from the IPAM pool connected to the regional hub, team deploy identity trusting only the team repo, Reader for the team, budget alerts at 80% and 100%. With `agents` set: the runtime managed identity the agents run as, and one Entra Agent ID per agent trusting only it |
| workload | the team's subscription and GitHub | The team's own state storage, backup vaults with tag-based backup per tier, the team repo from `templates/team-repo` (Azure starter and OIDC deploy workflow), and the DR targets for the tier. With `agents` set: Foundry Agent Service in the standard setup (own storage, AI Search and Cosmos DB, all behind private endpoints with customer-managed keys), injected into the team VNet, with models only through the platform AI gateway |

Decommissioning is the `decommission` date on the subscription part; see `modules/azure/subscription-vending`. ## Models

Teams don't deploy models. They call the shared gateway (`platform/azure/50-network/sydney/ai.tf`), which admits the agents' runtime identity by Entra client ID, checks the deployment is approved for the team, caps tokens a minute and calls a regional deployment in Australia East or Southeast with its own managed identity. To give a team access, add its `gateway_client_id` (an output of the subscription part) and approved deployments to `ai_teams`. GR-13 refuses any Global or Data Zone deployment anywhere in the group.

## DR

Set `regions` to every region the app runs in, primary first. A critical prod app needs Sydney and Melbourne (active-active); agent threads in Cosmos DB then replicate to Melbourne. The yearly test is [DR test runbook](../../../docs/runbooks/dr-test.md).
