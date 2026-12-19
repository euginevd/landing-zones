# Read-only console access for the team's people, through groups synced from Entra ID.

data "aws_identitystore_group" "this" {
  for_each          = var.assignments
  identity_store_id = var.identity_store_id
  alternate_identifier {
    unique_attribute {
      attribute_path  = "DisplayName"
      attribute_value = each.key
    }
  }
}

resource "aws_ssoadmin_account_assignment" "this" {
  for_each           = var.assignments
  instance_arn       = var.instance_arn
  permission_set_arn = each.value
  principal_id       = data.aws_identitystore_group.this[each.key].group_id
  principal_type     = "GROUP"
  target_id          = var.account_id
  target_type        = "AWS_ACCOUNT"
}
