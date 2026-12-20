# Creates the account in a Control Tower registered OU (auto-enrolment), with a budget and its SCPs.

resource "aws_organizations_account" "this" {
  name                       = var.name
  email                      = "aws+${var.name}@${var.email_domain}"
  parent_id                  = var.decommission ? var.suspended_ou_id : var.ou_id
  role_name                  = "AWSControlTowerExecution"
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = false
  tags                       = merge(var.tags, { backup = var.backup_tier })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [role_name, iam_user_access_to_billing]
  }
}

resource "aws_organizations_policy_attachment" "data_residency" {
  count     = var.data_residency_policy_id == null ? 0 : 1
  policy_id = var.data_residency_policy_id
  target_id = aws_organizations_account.this.id
}

resource "aws_budgets_budget" "this" {
  name         = "${var.name}-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name   = "LinkedAccount"
    values = [aws_organizations_account.this.id]
  }

  dynamic "notification" {
    for_each = {
      forecast-80 = { threshold = 80, type = "FORECASTED" }
      actual-80   = { threshold = 80, type = "ACTUAL" }
      actual-100  = { threshold = 100, type = "ACTUAL" }
    }
    content {
      comparison_operator        = "GREATER_THAN"
      threshold                  = notification.value.threshold
      threshold_type             = "PERCENTAGE"
      notification_type          = notification.value.type
      subscriber_email_addresses = var.budget_emails
    }
  }
}

# Security, billing and operations notices from AWS go to the owning team, not only the root mailbox.
resource "aws_account_alternate_contact" "this" {
  for_each = {
    SECURITY   = var.contacts.security
    BILLING    = var.contacts.billing
    OPERATIONS = var.contacts.operations
  }
  account_id             = aws_organizations_account.this.id
  alternate_contact_type = each.key
  name                   = var.tags["owner"]
  title                  = "${title(lower(each.key))} contact"
  email_address          = each.value
  phone_number           = var.contacts.phone
}
