# Tool hooks (docs/spec/tooling.md): vendor connector roles in every account and server agents, from policies/tooling/connectors.yaml.

locals {
  tooling = yamldecode(file("${path.module}/../../../policies/tooling/connectors.yaml"))
}

module "tool_connectors" {
  source        = "../../../modules/aws/tool-connectors"
  connectors    = { for k, c in local.tooling.connectors : k => c.aws if can(c.aws.principal) }
  server_agents = { for k, a in local.tooling.server_agents : k => a.aws_package }
  target_ou_ids = [local.root_id]
  home_region   = var.home_region
  regions       = var.regions
}

output "tool_connectors" {
  description = "Tool connector roles in every account, and server agents."
  value       = { roles = module.tool_connectors.roles, agents = module.tool_connectors.agents }
}
