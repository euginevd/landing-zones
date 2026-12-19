# GR-09: no client secrets on app registrations, through the tenant's default app management policy.
locals {
  secrets_banned_from = "2026-12-19T00:00:00Z"
  credential_bans = [
    { restrictionType = "passwordAddition", maxLifetime = null, restrictForAppsCreatedAfterDateTime = local.secrets_banned_from },
    { restrictionType = "customPasswordAddition", maxLifetime = null, restrictForAppsCreatedAfterDateTime = local.secrets_banned_from },
    { restrictionType = "symmetricKeyAddition", maxLifetime = null, restrictForAppsCreatedAfterDateTime = local.secrets_banned_from },
  ]
}

resource "msgraph_update_resource" "app_management_policy" {
  url = "policies/defaultAppManagementPolicy"
  body = {
    isEnabled                    = true
    applicationRestrictions      = { passwordCredentials = local.credential_bans }
    servicePrincipalRestrictions = { passwordCredentials = local.credential_bans }
  }
}
