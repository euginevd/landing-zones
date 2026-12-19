# azure/agent-identity

Gives every AI agent its own Microsoft Entra Agent ID. One agent identity blueprint per team app, its blueprint principal, a federated credential that trusts only the app's runtime managed identity (no secrets), and one agent identity per agent, each with the team's owners group as sponsor.

Uses the `microsoft/msgraph` provider, since `azuread` has no Agent ID resources yet. Agent identities are still on the Graph beta endpoint; blueprints are on v1.0. The pipeline's Graph app needs `AgentIdentityBlueprint.Create`, `AgentIdentityBlueprint.AddRemoveCreds.All` and `AgentIdentity.Create`.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `agents` | Agent names; each gets its own Entra Agent ID from the blueprint. | `set(string)` | n/a | yes |
| `blueprint_name` | Agent identity blueprint display name, one per team app, for example aml-agents-prod. | `string` | n/a | yes |
| `runtime_identity_principal_id` | Principal ID of the managed identity the agents run as; the blueprint trusts only it. No secrets. | `string` | n/a | yes |
| `sponsor_group_ids` | Entra group object IDs accountable for the agents (the team's owners group). | `list(string)` | n/a | yes |
| `tenant_id` | Entra tenant ID, the issuer for the managed identity credential. | `string` | n/a | yes |

## Outputs

| Name | Description |
| --- | --- |
| `agent_ids` | Agent identity object IDs by agent, for role assignments. |
| `agent_names` | Agent identity display names by agent. |
| `blueprint_app_id` | Blueprint client ID. |
| `credential_subject` | The only credential the blueprint trusts: the runtime managed identity. |
<!-- END_TF_DOCS -->
