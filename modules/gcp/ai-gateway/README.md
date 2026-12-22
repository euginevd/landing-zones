# gcp/ai-gateway

The group's shared AI gateway in `infra-ai-platform` (docs/spec/gcp.md section 11, decision gcp/0011).

- Apigee, PSC only (no VPC peering), instances in Sydney and Melbourne on HSM keys, reached at `ai.gcp.reef.internal` through PSC endpoints in the hub.
- The proxy in `apiproxy/` checks the caller's Google identity (VerifyIAM), screens prompts and responses with Model Armor, and enforces each team's token quota from its API product. The team's product key only selects the quota; it isn't what authenticates the caller. The pipeline zips `apiproxy/` and passes it as `proxy_bundle`.
- Targets are the Vertex AI regional endpoints in Sydney and Melbourne only. The approved model list is enforced twice: by `vertexai.allowedModels` (GR-13) everywhere, and by each team's product here.
- Model Armor: an `lz-default` template per region and an org-wide floor setting that blocks on every Vertex AI and Google MCP server call.
- Agent Gateway: client-to-agent and agent-to-anywhere gateways per region, with agent egress through a network attachment in the hub.

<!-- BEGIN_TF_DOCS -->
## Inputs

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | --- |
| `approved_models` | Model IDs from GR-13 (vertexai.allowedModels), e.g. publishers/google/models/gemini-3.5-flash. | `list(string)` | n/a | yes |
| `labels` | Mandatory labels. | `map(string)` | n/a | yes |
| `network` | Hub VPC, the AI subnet range per region and the internal DNS zone. | `object(…)` | n/a | yes |
| `org_id` | Organisation ID, for the Model Armor floor setting. | `string` | n/a | yes |
| `project_id` | infra-ai-platform project. | `string` | n/a | yes |
| `proxy_bundle` | Zipped apiproxy/ built by the pipeline; null skips the proxy deployment. | `string` | `null` | no |
| `regions` | Regions the gateway runs in: key => location. Australia only. | `map(string)` | see `variables.tf` | no |
| `teams` | Team => models it may call (from approved_models), tokens a minute, and suspended to stop it (kill switch). | `map(…)` | `{}` | no |

## Outputs

| Name | Description |
| --- | --- |
| `agent_gateways` | <region>/<path> => Agent Gateway ID. |
| `endpoints` | Vertex AI regional endpoints behind the gateway. |
| `model_armor` | Template per region and the org floor. |
| `protection` | Settings the tests check. |
| `suspended_teams` | Teams stopped by the kill switch. |
| `team_products` | Team => API product with its models and quota. |
| `url` | Private gateway address teams call. |
<!-- END_TF_DOCS -->
