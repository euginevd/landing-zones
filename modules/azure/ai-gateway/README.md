# azure/ai-gateway

The shared AI gateway in infra-ai-platform, after Microsoft's AI Landing Zone and the baseline Foundry architecture.

- API Management Premium in internal VNet mode, zone-redundant, with old TLS and ciphers off. Its hostnames resolve through a private `azure-api.net` zone linked to the regional resolver.
- One AI Services account per Australian region (Australia East and Southeast): no keys, no public access, outbound restricted, customer-managed keys from a premium Key Vault, private endpoints in the central Private Link zones.
- Every deployment is regional (`Standard` or `ProvisionedManaged`) and sits behind the `lz-default` Content Safety policy: hate, sexual, violence and self-harm filtered both ways, prompt shields for jailbreaks and indirect attacks, and protected material.
- The API policy validates the caller's Entra token, maps its client ID to a team, refuses deployments the team isn't approved for, applies the team's token limit, emits token metrics by team and deployment, and calls the models with the gateway's managed identity. Throttling or errors in one region fail over to the other.
- Logs and metrics go to the operations workspace; Defender for AI services is on for the subscription.

Model availability changes often. Check that a model has a regional Standard deployment in both regions before adding it, and add it to GR-13 first.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `code` | Home region code, such as syd. | `string` | n/a | yes |
| `dns_servers` | Regional DNS resolver inbound IPs. | `list(string)` | n/a | yes |
| `location` | Home region for the gateway and network. | `string` | n/a | yes |
| `log_analytics_workspace_id` | Operations workspace for gateway and model logs. | `string` | n/a | yes |
| `models` | Approved models: deployment name => format, model, version, SKU and capacity (thousands of tokens a minute). | `map(…)` | n/a | yes |
| `private_dns_zone_ids` | Central Private Link zones by name. | `map(string)` | n/a | yes |
| `tags` | Tags. | `map(string)` | n/a | yes |
| `tenant_id` | Entra tenant that issues callers' tokens. | `string` | n/a | yes |
| `vnet_prefix` | AI platform VNet range, from the IP plan. | `string` | n/a | yes |
| `bank_range` | Addresses allowed to reach the private endpoints. Spelled out because the VirtualNetwork tag isn't documented to cover networks behind a Virtual WAN hub. | `string` | `"10.0.0.0/8"` | no |
| `content_filter_threshold` | Severity at which harm categories are blocked: Low, Medium or High. | `string` | `"Medium"` | no |
| `model_locations` | Regions that host model deployments, by code. Australia only for customer data. | `map(string)` | see `variables.tf` | no |
| `publisher_email` | API Management publisher contact. Fictional. | `string` | `"ai-platform@bank.example.com"` | no |
| `setup_ips` | Public IPv4 addresses allowed in for the first build only, before the private endpoints exist. Empty means private only. | `list(string)` | `[]` | no |
| `teams` | Teams allowed through the gateway: Entra client IDs of their agents, approved deployments, token limit a minute, and suspended to stop them (kill switch). | `map(…)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `accounts` | Model accounts by region code, with their protections. |
| `apim_dns_zone_id` | Private zone for the gateway's hostnames, linked to the resolver. |
| `content_filters` | Content Safety filters on every deployment. |
| `deployments` | Model deployments by region/name, with SKU and content filter. |
| `gateway_url` | Private gateway endpoint for agents. |
| `policy_xml` | Gateway API policy, for the tests. |
| `suspended_teams` | Teams stopped by the kill switch. |
| `team_access` | Per-team approved deployments and token limits enforced by the gateway. |
| `vnet_id` | AI platform VNet, connected to the hub. |
<!-- END_TF_DOCS -->
