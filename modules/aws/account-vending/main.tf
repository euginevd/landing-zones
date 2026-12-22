# Creates the account in a Control Tower registered OU (auto-enrolment), with a budget and its SCPs.

locals {
  decommissioning = var.decommission != null
  close_after     = local.decommissioning ? timeadd("${var.decommission}T00:00:00Z", "${var.hold_days * 24}h") : null
  close_now       = local.decommissioning ? timecmp(plantimestamp(), local.close_after) >= 0 : false
}

# Step 4 of decommissioning: after the hold, dropping the account closes it. AWS keeps it recoverable for 90 days.
resource "aws_organizations_account" "this" {
  count                      = local.close_now ? 0 : 1
  name                       = var.name
  email                      = "aws+${var.name}@${var.email_domain}"
  parent_id                  = local.decommissioning ? var.suspended_ou_id : var.ou_id
  role_name                  = "AWSControlTowerExecution"
  iam_user_access_to_billing = "DENY"
  close_on_deletion          = local.decommissioning
  tags                       = merge(var.tags, { backup = var.backup_tier })

  lifecycle {
    ignore_changes = [role_name, iam_user_access_to_billing]
  }
}

moved {
  from = aws_organizations_account.this
  to   = aws_organizations_account.this[0]
}

# Keeps the account ID through the closing apply, so the rest of the tenant still plans.
resource "terraform_data" "account_id" {
  input = one(aws_organizations_account.this[*].id)
  lifecycle {
    ignore_changes = [input]
  }
}

resource "aws_organizations_policy_attachment" "data_residency" {
  count     = var.data_residency_policy_id == null || local.close_now ? 0 : 1
  policy_id = var.data_residency_policy_id
  target_id = aws_organizations_account.this[0].id
}

moved {
  from = aws_budgets_budget.this
  to   = aws_budgets_budget.this[0]
}

resource "aws_budgets_budget" "this" {
  count        = local.close_now ? 0 : 1
  name         = "${var.name}-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  cost_filter {
    name   = "LinkedAccount"
    values = [aws_organizations_account.this[0].id]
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

# GR-13: at 100% of the budget the AI kill switch goes on this account. In prod a person approves it first (decision aws/0030).
resource "aws_budgets_budget_action" "ai_cap" {
  count              = var.ai_cap == null || local.close_now ? 0 : 1
  budget_name        = aws_budgets_budget.this[0].name
  action_type        = "APPLY_SCP_POLICY"
  approval_model     = var.ai_cap.automatic ? "AUTOMATIC" : "MANUAL"
  notification_type  = "ACTUAL"
  execution_role_arn = var.ai_cap.role_arn
  action_threshold {
    action_threshold_type  = "PERCENTAGE"
    action_threshold_value = 100
  }
  definition {
    scp_action_definition {
      policy_id  = var.ai_cap.policy_id
      target_ids = [aws_organizations_account.this[0].id]
    }
  }
  dynamic "subscriber" {
    for_each = toset(var.budget_emails)
    content {
      address           = subscriber.value
      subscription_type = "EMAIL"
    }
  }
}

# Security, billing and operations notices from AWS go to the owning team, not only the root mailbox.
resource "aws_account_alternate_contact" "this" {
  for_each = local.close_now ? {} : {
    SECURITY   = var.contacts.security
    BILLING    = var.contacts.billing
    OPERATIONS = var.contacts.operations
  }
  account_id             = aws_organizations_account.this[0].id
  alternate_contact_type = each.key
  name                   = var.tags["owner"]
  title                  = "${title(lower(each.key))} contact"
  email_address          = each.value
  phone_number           = var.contacts.phone
}
