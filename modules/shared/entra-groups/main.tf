# Team access groups in Entra, named cld-team-app-env-role (docs/spec/identity.md 2).
# The pipeline creates them empty; membership comes from SailPoint with manager approval.
resource "azuread_group" "this" {
  for_each                = toset(var.roles)
  display_name            = "${var.group_prefix}-${each.value}"
  description             = "${var.description} (${each.value})"
  security_enabled        = true
  mail_enabled            = false
  assignable_to_role      = false
  prevent_duplicate_names = true
  owners                  = var.owners

  lifecycle {
    # SailPoint owns membership, never Terraform.
    ignore_changes = [members]
  }
}
