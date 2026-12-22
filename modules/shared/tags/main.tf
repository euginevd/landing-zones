# Builds the seven required tags (docs/standards/tagging.md), plus repo and commit for traceability. Keys are lowercase with dashes,
# and values are kept to label-safe characters so the same map works as AWS tags, Azure tags
# and GCP labels.
locals {
  required = {
    "app-code"            = var.app
    "environment"         = var.environment
    "owner"               = var.owner
    "company"             = var.company
    "cost-centre"         = var.cost_centre
    "data-classification" = var.data_class
    "criticality"         = var.criticality
  }
  tags = merge(local.required, { "repo" = var.repo, "commit" = var.commit }, var.expiry == null ? {} : { "expiry" = var.expiry })
}
