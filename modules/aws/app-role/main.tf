# An app role inside the vended permissions boundary (decision aws/0021). Team repos create every IAM role through
# this module: the deploy role may only create roles named <prefix>-* with this boundary attached.

locals {
  role_name = "${var.prefix}-${var.name}"
}

resource "aws_iam_role" "this" {
  name                 = local.role_name
  description          = var.description
  assume_role_policy   = var.assume_role_policy
  permissions_boundary = var.permissions_boundary_arn
  max_session_duration = var.max_session_duration

  lifecycle {
    precondition {
      condition     = endswith(var.permissions_boundary_arn, ":policy/${var.prefix}-boundary")
      error_message = "The boundary must be this account's own, ${var.prefix}-boundary."
    }
    precondition {
      condition     = length(local.role_name) <= 64
      error_message = "${local.role_name} is longer than IAM's 64 characters."
    }
  }
}

resource "aws_iam_role_policy" "this" {
  for_each = var.inline_policies
  name     = each.key
  role     = aws_iam_role.this.name
  policy   = each.value
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each   = toset(var.managed_policy_arns)
  role       = aws_iam_role.this.name
  policy_arn = each.value
}
