# Shared blueprint base, firewall part: runs in infra-network and adds the app's network to the hub firewall's lists: the
# approved destinations it may reach (decision aws/0033) and the apps on-premises may reach (aws/0034). Removed on decommission.

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/50-network/${var.region}.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  hub        = data.terraform_remote_state.network.outputs.hub
  aws_region = { sydney = "ap-southeast-2", melbourne = "ap-southeast-4", singapore = "ap-southeast-1" }[var.region]

  # List name => prefix list. Known at plan time, so the names can key the entries.
  lists = var.decommission ? {} : merge(
    { for d in var.destinations : d => local.hub.destination_lists[d] },
    var.on_prem ? { on-premises = local.hub.on_prem_list } : {},
  )
}

resource "aws_ec2_managed_prefix_list_entry" "app" {
  for_each       = local.lists
  region         = local.aws_region
  prefix_list_id = each.value
  cidr           = var.cidr
  description    = var.account_name

  lifecycle {
    precondition {
      condition     = local.hub.firewall_vendor == "native"
      error_message = "The app lists are built for AWS Network Firewall. With Palo Alto, the network team adds the rules there first."
    }
  }
}
