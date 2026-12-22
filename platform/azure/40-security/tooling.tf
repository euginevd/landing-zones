# Tool hooks (docs/spec/tooling.md): vendor connector apps with narrow roles at the group's root, from policies/tooling/connectors.yaml.
# Server agents come with the approved images and Azure Arc (decision 0058).

locals {
  tooling = yamldecode(file("${path.module}/../../../policies/tooling/connectors.yaml"))
}

module "tool_connectors" {
  source     = "../../../modules/azure/tool-connectors"
  connectors = { for k, c in local.tooling.connectors : k => c.azure if can(c.azure.app_id) }
  scope      = local.mg_id.root
}

output "tool_connectors" {
  description = "Tool connector roles at the group's root management group."
  value       = module.tool_connectors.grants
}
