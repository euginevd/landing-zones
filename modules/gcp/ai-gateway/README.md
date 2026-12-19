# modules/gcp/ai-gateway

The bank's shared AI gateway in `infra-ai-platform` (docs/spec/gcp.md section 11, decision gcp/0011).

- Apigee, PSC only (no VPC peering), instances in Sydney and Melbourne on HSM keys, reached at `ai.gcp.bank.internal` through PSC endpoints in the hub.
- The proxy in `apiproxy/` checks the caller's Google identity (VerifyIAM), screens prompts and responses with Model Armor, and enforces each team's token quota from its API product. The team's product key only selects the quota; it isn't what authenticates the caller. The pipeline zips `apiproxy/` and passes it as `proxy_bundle`.
- Targets are the Vertex AI regional endpoints in Sydney and Melbourne only. The approved model list is enforced twice: by `vertexai.allowedModels` (GR-13) everywhere, and by each team's product here.
- Model Armor: an `lz-default` template per region and an org-wide floor setting that blocks on every Vertex AI and Google MCP server call.
- Agent Gateway: client-to-agent and agent-to-anywhere gateways per region, with agent egress through a network attachment in the hub.
