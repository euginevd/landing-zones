# AI, only when the request switches it on (decision aws/0031): approved Claude models through Bedrock in Sydney and Melbourne.
# Exact versions are GR-13's list, enforced by SCP on every account; the boundary here narrows it to Claude and to Australia.

locals {
  ai_regions = ["ap-southeast-2", "ap-southeast-4"]
  ai_boundary = var.ai ? [{
    Sid    = "ApprovedModels"
    Effect = "Allow"
    Action = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream", "bedrock:Converse", "bedrock:ConverseStream"]
    Resource = flatten([for r in local.ai_regions : [
      "arn:aws:bedrock:${r}::foundation-model/anthropic.claude-*",
      "arn:aws:bedrock:${r}:*:inference-profile/au.anthropic.claude-*",
      "arn:aws:bedrock:${r}:*:application-inference-profile/*",
    ]])
  }] : []

  # The tags that carry model spend to its owner, and the name each takes in a statement ID (decision aws/0026).
  profile_cost_tags = { app-code = "AppCode", cost-centre = "CostCentre", environment = "Environment" }
  model_profiles    = "arn:aws:bedrock:*:${module.base.account_id}:application-inference-profile/*"
}

# The team repo makes its own model profiles, and can't make one without the account's cost tags or take them off later.
resource "aws_iam_role_policy" "deploy_model_profiles" {
  count = var.ai && var.account_level ? 1 : 0
  name  = "tagged-model-profiles"
  role  = "${var.account_name}-deploy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [for key, sid in local.profile_cost_tags : {
        Sid       = "CreateWith${sid}"
        Effect    = "Deny"
        Action    = "bedrock:CreateInferenceProfile"
        Resource  = "*"
        Condition = { StringNotEquals = { "aws:RequestTag/${key}" = var.tags[key] } }
      }],
      [for key, sid in local.profile_cost_tags : {
        Sid      = "Keep${sid}"
        Effect   = "Deny"
        Action   = "bedrock:TagResource"
        Resource = local.model_profiles
        Condition = {
          StringNotEquals = { "aws:RequestTag/${key}" = var.tags[key] }
          Null            = { "aws:RequestTag/${key}" = "false" }
        }
      }],
      [{
        Sid       = "KeepCostTags"
        Effect    = "Deny"
        Action    = "bedrock:UntagResource"
        Resource  = local.model_profiles
        Condition = { "ForAnyValue:StringEquals" = { "aws:TagKeys" = keys(local.profile_cost_tags) } }
      }],
    )
  })
  depends_on = [module.base]
}

# Every prompt and answer goes to the log archive.
resource "aws_bedrock_model_invocation_logging_configuration" "this" {
  count  = var.ai ? 1 : 0
  region = module.base.aws_region
  logging_config {
    text_data_delivery_enabled      = true
    embedding_data_delivery_enabled = false
    image_data_delivery_enabled     = false
    video_data_delivery_enabled     = false
    s3_config {
      bucket_name = module.base.log_bucket
      key_prefix  = "bedrock/${module.base.account_id}"
    }
  }
}
