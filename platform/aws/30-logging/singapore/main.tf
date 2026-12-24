# Layer 30, Singapore (decision 0084). There's no log archive or Security Lake here: Singapore's logs land in Sydney's.
# What's left is the region's live view for operators (observability.tf), which shares each account's own data and stores none.

module "tags" {
  source      = "../../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  org_id = data.terraform_remote_state.bootstrap.outputs.organization_id
}
