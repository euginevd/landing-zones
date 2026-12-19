# Signs in as the group-management app through GitHub OIDC (ARM_USE_OIDC=true in the pipeline).
provider "azuread" {
  tenant_id = var.tenant_id
}
