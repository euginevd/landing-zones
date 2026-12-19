# azure/agent-identity

Gives every AI agent its own Microsoft Entra Agent ID. One agent identity blueprint per team app, its blueprint principal, a federated credential that trusts only the app's runtime managed identity (no secrets), and one agent identity per agent, each with the team's owners group as sponsor.

Uses the `microsoft/msgraph` provider, since `azuread` has no Agent ID resources yet. Agent identities are still on the Graph beta endpoint; blueprints are on v1.0. The pipeline's Graph app needs `AgentIdentityBlueprint.Create`, `AgentIdentityBlueprint.AddRemoveCreds.All` and `AgentIdentity.Create`.
