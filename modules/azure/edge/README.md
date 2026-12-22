# azure/edge

Azure's single front door for public apps (docs/spec/azure.md section 7), applied once from `platform/azure/50-network/sydney`:

- Front Door Premium in infra-connectivity with a WAF in Prevention mode (Default Rule Set 2.1, Bot Manager 1.1, a per-client rate limit), a shared endpoint and diagnostic logs. Teams add custom domains and Private Link origins, so their apps stay private.
- Policies at the group root: WAF must be on for Front Door and Application Gateway, and public IPs in the critical tier without DDoS Network Protection are flagged. In Online, a public IP is refused unless it is tagged as an approved Application Gateway exception.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `reef_mg_id` | Group root management group, where the edge policies are assigned. | `string` | n/a | yes |
| `location` | Region for the resource group. | `string` | n/a | yes |
| `log_analytics_workspace_id` | Operations workspace for Front Door and WAF logs. | `string` | n/a | yes |
| `online_mg_id` | Online management group, where public IPs are only allowed behind Application Gateway WAF. | `string` | n/a | yes |
| `resource_group_name` | Resource group for Front Door, in infra-connectivity. | `string` | n/a | yes |
| `rate_limit_per_minute` | Requests per minute from one client IP before Front Door blocks it. | `number` | `1000` | no |
| `tags` | Tags from modules/shared/tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `edge_policies` | Edge policy references and their scope. |
| `frontdoor_profile_id` | Front Door profile, where teams add Private Link origins. |
| `waf` | Front Door WAF settings. |
<!-- END_TF_DOCS -->
