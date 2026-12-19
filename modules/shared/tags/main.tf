# Builds the eight required tags (docs/standards/tagging.md). Keys are lowercase with dashes,
# and values are kept to label-safe characters so the same map works as AWS tags, Azure tags
# and GCP labels.
locals {
  required = {
    "app"         = var.app
    "owner"       = var.owner
    "cost-centre" = var.cost_centre
    "environment" = var.environment
    "data-class"  = var.data_class
    "criticality" = var.criticality
    "repo"        = var.repo
    "commit"      = var.commit
  }
  tags = merge(local.required, var.expiry == null ? {} : { "expiry" = var.expiry })
}
