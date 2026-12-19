# Tool hooks (docs/spec/tooling.md): vendor connectors at the organisation and server agents, from policies/tooling/connectors.yaml.

locals {
  tooling = yamldecode(file("${path.module}/../../../policies/tooling/connectors.yaml"))
}

module "tool_connectors" {
  source        = "../../../modules/gcp/tool-connectors"
  org_id        = module.config.org_id
  connectors    = { for k, c in local.tooling.connectors : k => c.gcp if can(c.gcp.member) }
  server_agents = { for k, a in local.tooling.server_agents : k => { linux = a.linux_package, windows = a.windows_package } }
  agent_folders = local.agent_folders
}

output "tool_connectors" {
  description = "Tool connectors at the organisation, and server agents."
  value       = { grants = module.tool_connectors.grants, agents = module.tool_connectors.agents }
}
