# Shared blueprint base, egress part: runs in infra-network and adds the app's network to the lists the hub firewall lets out
# to its approved destinations (decision aws/0033), removed on decommission.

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
}

resource "aws_ec2_managed_prefix_list_entry" "app" {
  for_each       = var.decommission ? toset([]) : var.destinations
  region         = local.aws_region
  prefix_list_id = local.hub.destination_lists[each.key]
  cidr           = var.cidr
  description    = var.account_name

  lifecycle {
    precondition {
      condition     = local.hub.firewall_vendor == "native"
      error_message = "Approved destinations are built for AWS Network Firewall. With Palo Alto, the network team adds the rule there first."
    }
  }
}
