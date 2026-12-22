# AWS Budgets attaches the AI kill switch with this role when an account reaches its budget (GR-13, decision aws/0030).

data "aws_caller_identity" "management" {}

resource "aws_iam_role" "budget_action" {
  name        = "lz-budget-action"
  description = "AWS Budgets only: attaches and detaches the AI kill switch"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "budgets.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.management.account_id }
        ArnLike      = { "aws:SourceArn" = "arn:${data.aws_partition.current.partition}:budgets::${data.aws_caller_identity.management.account_id}:budget/*" }
      }
    }]
  })
}

resource "aws_iam_role_policy" "budget_action" {
  name = "ai-kill-switch"
  role = aws_iam_role.budget_action.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "KillSwitchOnly"
        Effect   = "Allow"
        Action   = ["organizations:AttachPolicy", "organizations:DetachPolicy"]
        Resource = [aws_organizations_policy.this["lz-scp-ai-kill-switch"].arn, "arn:${data.aws_partition.current.partition}:organizations::${data.aws_caller_identity.management.account_id}:account/*"]
      },
    ]
  })
}
