module "edge" {
  count       = local.create_global ? 1 : 0
  source      = "../../../../modules/gcp/edge"
  org_id      = module.config.org_id
  project_id  = local.pids.network
  hub_network = local.core.networks.hub.id
  hub_subnets = { (local.r.location) = module.region.hub_subnet }
  apps        = var.public_apps
  labels      = module.labels.tags
}
