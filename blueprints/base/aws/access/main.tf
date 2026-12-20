# Shared blueprint base, access part: runs in infra-identity and gives the team read-only console access, removed on decommission.

data "terraform_remote_state" "identity" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/20-identity.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

module "access" {
  source            = "../../../../modules/aws/team-access"
  account_id        = var.account_id
  instance_arn      = data.terraform_remote_state.identity.outputs.identity_center_instance_arn
  identity_store_id = data.terraform_remote_state.identity.outputs.identity_store_id
  assignments       = var.decommission ? {} : { (var.readonly_group) = data.terraform_remote_state.identity.outputs.permission_set_arns["lz-readonly"] }
}
