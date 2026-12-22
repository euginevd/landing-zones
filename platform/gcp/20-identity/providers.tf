provider "google" {
  region                = module.config.regions.sydney.location
  user_project_override = true
  billing_project       = module.config.project_ids.seed
  # The default scopes, plus Cloud Identity policies for the break-glass passkey setting.
  scopes = [
    "https://www.googleapis.com/auth/cloud-platform",
    "https://www.googleapis.com/auth/userinfo.email",
    "https://www.googleapis.com/auth/cloud-identity.policies",
  ]
}
