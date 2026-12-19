provider "google" {
  region                = module.config.regions.sydney.location
  user_project_override = true
  billing_project       = module.config.project_ids.seed
}

provider "google-beta" {
  region                = module.config.regions.sydney.location
  user_project_override = true
  billing_project       = module.config.project_ids.seed
}
