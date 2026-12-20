module "config" {
  source = "../../../modules/azure/platform-config"
}

module "tags" {
  source      = "../../../modules/shared/tags"
  app         = "plat"
  owner       = "plat-owners"
  cost_centre = "cc-1000"
  environment = "prod"
  data_class  = "internal"
  criticality = "critical"
  commit      = var.commit
}

locals {
  location  = module.config.regions.sydney.location
  tenant_mg = "/providers/Microsoft.Management/managementGroups/${module.config.tenant_id}"

  # The only roles the deploy identity may grant: what layers 10 to 60, vending and the ALZ policy identities hand out.
  # Never Owner, User Access Administrator or an unconditioned admin role (#220); tests/bootstrap.tftest.hcl checks it.
  deploy_grantable_roles = {
    "Reader"                                         = "acdd72a7-3385-48ef-bd42-f606fba81ae7"
    "Contributor"                                    = "b24988ac-6180-42a0-ab88-20f7382dd24c"
    "Role Based Access Control Administrator"        = "f58310d9-a9f6-439a-9e8d-f62e7b41a168" # vended deploy identities, always with their own condition
    "Security Admin"                                 = "fb1c8493-542b-48eb-b624-b4c8fea62acd"
    "Security Reader"                                = "39bc4728-0917-49c7-9d2c-d95423bc2eb4"
    "Microsoft Sentinel Contributor"                 = "ab8e14d6-4a74-4a29-9ba8-549422addade"
    "Cost Management Contributor"                    = "434105ed-43f6-45c7-a02f-909b2ba83430"
    "Cost Management Reader"                         = "72fafb9e-0641-4937-9268-a91bfd8191a3"
    "Support Request Contributor"                    = "cfd33db0-3dd1-45e3-aa9d-cdbdf3b6f24e"
    "Tag Contributor"                                = "4a9ae827-6dc8-4573-8ac7-8239d42aa03f"
    "Monitoring Contributor"                         = "749f88d5-cbae-40b8-bcfc-e573ddc772fa"
    "Monitoring Policy Contributor"                  = "47be4a87-7950-4631-9daf-b664a405f074"
    "Log Analytics Contributor"                      = "92aaf0da-9dab-42b6-94a3-d43ce8d16293"
    "Network Contributor"                            = "4d97b98b-1d4f-4787-a291-c67834d212e7"
    "Private DNS Zone Contributor"                   = "b12aa53e-6015-4669-85d0-8515ebb3ae7f"
    "Virtual Machine Contributor"                    = "9980e02c-c2be-4d73-94e8-173b1dc7cf3c"
    "Managed Identity Operator"                      = "f1a07417-d97a-45cb-824c-7a7467783830"
    "Azure Connected Machine Onboarding"             = "b64e21ea-ac4e-4cdf-9dc9-5b892992bee7"
    "Azure Connected Machine Resource Administrator" = "cd570a14-e51a-42ad-bac8-bafd67325302"
    "Scheduled Patching Contributor"                 = "cd08ab90-6b14-449c-ad9a-8f8e549482c6"
    "Backup Contributor"                             = "5e467623-bb1f-42f4-a55d-6e525e11384b"
    "Storage Account Contributor"                    = "17d1049b-9a84-46fb-8f53-869881c3d3ab"
    "Storage Blob Data Contributor"                  = "ba92f5b4-2d11-453d-a403-e96b0029c9fe"
    "Storage Blob Data Reader"                       = "2a2b9908-6ea1-4ae2-8e65-a410df84e7d1"
    "Key Vault Contributor"                          = "f25e0fa2-a7c8-4377-a976-54943a77a395"
    "Key Vault Reader"                               = "21090545-7ca7-4776-b22c-e363652d74d2"
    "Key Vault Secrets User"                         = "4633458b-17de-408a-b874-0445c86b69e6"
    "Key Vault Certificate User"                     = "db79e9a7-68ee-4b58-9aeb-b90e7c24fcba"
    "Key Vault Crypto Service Encryption User"       = "e147488a-f6f5-4113-8e2d-b22465e65bf6"
    "Managed HSM contributor"                        = "18500a29-7fe2-46b2-a342-b16a415e101d"
    "Azure Event Hubs Data Receiver"                 = "a638d3c7-ab3a-418d-83e6-5f17a39d4fde"
    "Azure Event Hubs Data Owner"                    = "f526a384-b230-433a-b45c-95f59c4a2dec"
    "Azure Service Bus Data Owner"                   = "090c5cfd-751d-490a-894a-3ce6f1109419"
    "EventGrid Contributor"                          = "1e241071-0855-49ea-94dc-649edcd759de"
    "Cognitive Services Contributor"                 = "25fbc0a9-bd7c-42a3-aa1a-3b75d497ee68"
    "Cognitive Services OpenAI Contributor"          = "a001fd3d-188f-4b5d-821b-7da978bf7442"
    "Cognitive Services OpenAI User"                 = "5e0bd9bd-7b93-4f28-af87-19fc36ad61bd"
    "Search Service Contributor"                     = "7ca78c08-252a-4471-8644-bb5ff32d4ba0"
    "Search Index Data Contributor"                  = "8ebe5a00-799e-43f5-93ac-243d3dce84a7"
    "Cosmos DB Operator"                             = "230815da-be43-4aae-9cb4-875f7bd000aa"
    "DocumentDB Account Contributor"                 = "5bd9cd88-fe45-4216-938b-f97437e15450"
    "SQL DB Contributor"                             = "9b7fa17d-e63e-47b0-bb0a-15c516ac86ec"
    "SQL Server Contributor"                         = "6d8ee4ec-f05a-4a1d-8b00-a9b17e38b437"
    "SQL Security Manager"                           = "056cd41c-7e88-42e1-933e-88ba6a50c9c3"
    "SQL Managed Instance Contributor"               = "4939a1f6-9ae0-4e48-a1e0-f2cbe897382d"
    "Website Contributor"                            = "de139f84-1756-47ae-9be6-808fbbe84772"
    "API Management Service Contributor"             = "312a565d-c81f-4fd8-895a-4e21e48d571c"
    "Data Factory Contributor"                       = "673868aa-7521-48a0-acc6-0f60742d39f5"
    "Desktop Virtualization Workspace Contributor"   = "21efdde3-836f-432b-bf3d-3e8e734d4b2b"
    "Desktop Virtualization Host Pool Contributor"   = "e307426c-f9b6-4e81-87de-d99efb3c32bc"
    "Azure Kubernetes Service Contributor Role"      = "ed7f3fbd-7b88-4dd4-9017-9adb7ce333f8"
    "AcrPull"                                        = "7f951dda-4ed3-4680-a7ca-43fe172d538d"
    "ALZ policy role 088ab73d"                       = "088ab73d-1256-47ae-bea9-9de8e7131f31" # Guest Configuration remediation
    "ALZ policy role 18ed5180"                       = "18ed5180-3e48-46fd-8541-4ea054d57064" # AKS Policy add-on remediation
    "ALZ policy role 5e93ba01"                       = "5e93ba01-8f92-4c7a-b12a-801e3df23824" # AKS Defender remediation
    "ALZ policy role 8bb6f106"                       = "8bb6f106-b146-4ee6-a3f9-b9c5a96e0ae5" # AKS Defender remediation
  }

  # Write and delete of role assignments only for the roles above, and only to service principals and groups, never users.
  deploy_rbac_condition = join(" AND ", [for op in ["write", "delete"] : format(
    "((!(ActionMatches{'Microsoft.Authorization/roleAssignments/%s'})) OR (@%s[Microsoft.Authorization/roleAssignments:RoleDefinitionId] ForAnyOfAnyValues:GuidEquals {%s} AND @%s[Microsoft.Authorization/roleAssignments:PrincipalType] ForAnyOfAnyValues:StringEqualsIgnoreCase {'ServicePrincipal', 'Group'}))",
    op, op == "write" ? "Request" : "Resource", join(", ", sort(values(local.deploy_grantable_roles))), op == "write" ? "Request" : "Resource"
  )])
}

module "state" {
  source               = "../../../modules/azure/state-backend"
  resource_group_name  = module.config.state.resource_group_name
  storage_account_name = module.config.state.storage_account_name
  key_vault_name       = "kv-lz-tfstate-syd"
  location             = local.location
  tenant_id            = module.config.tenant_id
  allowed_subnet_ids   = var.runner_subnet_ids
  setup_ips            = var.setup_ips
  tags                 = module.tags.tags
}

resource "azurerm_resource_group" "identity" {
  name     = "rg-lz-pipeline-syd"
  location = local.location
  tags     = module.tags.tags
}

# Read-only identity for pull request plans; the data role lets it take the state lease.
module "plan" {
  source              = "../../../modules/azure/github-oidc-identity"
  name                = "id-lz-plan"
  resource_group_name = azurerm_resource_group.identity.name
  location            = local.location
  github_repository   = var.github_repository
  subjects            = ["pull_request", "environment:azure-plan"]
  role_assignments = {
    tenant = { scope = local.tenant_mg, role = "Reader" }
    state  = { scope = module.state.container_id, role = "Storage Blob Data Contributor" }
  }
  tags = module.tags.tags
}

# ALZ defines custom roles at the root (Subscription-Owner, Network-Management and others), which Contributor can't write.
resource "azurerm_role_definition" "role_definitions" {
  name        = "lz-role-definition-writer"
  scope       = local.tenant_mg
  description = "Create and update custom role definitions, for the ALZ library's roles. Grants nothing by itself."
  permissions {
    actions = ["Microsoft.Authorization/roleDefinitions/read", "Microsoft.Authorization/roleDefinitions/write", "Microsoft.Authorization/roleDefinitions/delete"]
  }
  assignable_scopes = [local.tenant_mg]
}

# Deploy identity for main, behind the azure-prod environment's required reviewers.
module "deploy" {
  source              = "../../../modules/azure/github-oidc-identity"
  name                = "id-lz-deploy"
  resource_group_name = azurerm_resource_group.identity.name
  location            = local.location
  github_repository   = var.github_repository
  subjects            = ["environment:azure-prod"]
  role_assignments = {
    tenant        = { scope = local.tenant_mg, role = "Contributor" }
    tenant_policy = { scope = local.tenant_mg, role = "Resource Policy Contributor" }
    tenant_rbac   = { scope = local.tenant_mg, role = "Role Based Access Control Administrator", condition = local.deploy_rbac_condition }
    tenant_roles  = { scope = local.tenant_mg, role = azurerm_role_definition.role_definitions.name }
    state         = { scope = module.state.container_id, role = "Storage Blob Data Contributor" }
  }
  tags = module.tags.tags
}

# Owner at the tenant root for the PIM-only platform admin group. Moved here from 20-identity so the pipeline never grants Owner (#220);
# this folder is applied by a person (README, "Moving the admin Owner grant").
resource "azurerm_role_assignment" "platform_admin_owner" {
  scope                = local.tenant_mg
  role_definition_name = "Owner"
  principal_id         = var.platform_admin_group_object_id
  principal_type       = "Group"
  description          = "Held only while PIM membership of cld-platform-admin is active."
}
