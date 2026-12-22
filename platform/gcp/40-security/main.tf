# Layer 40 (docs/spec/gcp.md section 5): guardrails as Organization Policy and IAM deny, SCC, Access Approval.

module "config" {
  source = "../../../modules/gcp/platform-config"
}

data "terraform_remote_state" "bootstrap" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/00-bootstrap" }
}

data "terraform_remote_state" "org" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/10-org" }
}

data "terraform_remote_state" "identity" {
  backend = "gcs"
  config  = { bucket = module.config.state.bucket, prefix = "${module.config.state.prefix}/20-identity" }
}

locals {
  org         = "organizations/${module.config.org_id}"
  folders     = data.terraform_remote_state.org.outputs.folders
  deploy_sa   = trimprefix(data.terraform_remote_state.bootstrap.outputs.service_accounts.deploy.member, "serviceAccount:")
  break_glass = data.terraform_remote_state.identity.outputs.break_glass_accounts
}

# Access Approval: Google staff access to group data needs approval. Access Transparency is switched on with Support.
resource "google_organization_access_approval_settings" "this" {
  organization_id     = module.config.org_id
  notification_emails = [var.secops_email]
  enrolled_services {
    cloud_product    = "all"
    enrollment_level = "BLOCK_ALL"
  }
}
