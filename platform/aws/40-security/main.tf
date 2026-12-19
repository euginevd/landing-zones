# Layer 40: guardrails, security services and backup (docs/spec/aws.md sections 5 and 8,
# docs/standards/guardrails.md). Day-one controls are attached for real; phase-two controls
# start on Policy Staging (audit first, then deny).

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "landing-zone"
  owner       = "platform"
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

data "terraform_remote_state" "org" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/10-org.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  org_id      = data.terraform_remote_state.bootstrap.outputs.organization_id
  root_id     = data.terraform_remote_state.bootstrap.outputs.root_id
  account_ids = data.terraform_remote_state.org.outputs.account_ids
  ou_ids      = data.terraform_remote_state.org.outputs.ou_ids
  guardrails  = "${path.module}/../../../policies/guardrails/aws"
}
