# Agent runtime pieces (docs/spec/aws.md section 11): per-agent identity, a private model profile, memory, tool gateway, invocation logs.

data "aws_caller_identity" "this" {}

data "terraform_remote_state" "bootstrap" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/00-bootstrap.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  account_id   = data.aws_caller_identity.this.account_id
  region_codes = { sydney = "syd", melbourne = "mel", singapore = "sgp" }
  log_bucket   = "lz-log-archive-${local.region_codes[var.region]}-${data.terraform_remote_state.bootstrap.outputs.core_account_ids["sec-log-archive"]}"
  agent_trust = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock-agentcore.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = { StringEquals = { "aws:SourceAccount" = local.account_id } }
    }]
  })
}

# Fallback for IAM for agents (preview at re:Invent 2026): one role per agent, so CloudTrail names the agent.
resource "aws_iam_role" "agent" {
  for_each             = var.account_level ? toset(var.agents) : toset([])
  name                 = "${var.account_name}-agent-${each.key}"
  assume_role_policy   = local.agent_trust
  max_session_duration = 3600
}

resource "aws_iam_role_policy" "agent" {
  for_each = aws_iam_role.agent
  name     = "invoke-approved-models"
  role     = each.value.name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "InvokeOwnProfile"
        Effect   = "Allow"
        Action   = ["bedrock:InvokeModel", "bedrock:InvokeModelWithResponseStream", "bedrock:Converse", "bedrock:ConverseStream"]
        Resource = ["arn:aws:bedrock:*:${local.account_id}:application-inference-profile/*", "arn:aws:bedrock:*::foundation-model/*", "arn:aws:bedrock:*:*:inference-profile/au.*"]
      },
      {
        Sid      = "Memory"
        Effect   = "Allow"
        Action   = ["bedrock-agentcore:CreateEvent", "bedrock-agentcore:GetEvent", "bedrock-agentcore:ListEvents", "bedrock-agentcore:RetrieveMemoryRecords"]
        Resource = "arn:aws:bedrock-agentcore:*:${local.account_id}:memory/*"
      },
      {
        Sid      = "Tools"
        Effect   = "Allow"
        Action   = "bedrock-agentcore:InvokeGateway"
        Resource = "arn:aws:bedrock-agentcore:*:${local.account_id}:gateway/*"
      },
    ]
  })
}

resource "aws_iam_role" "gateway" {
  count              = var.account_level ? 1 : 0
  name               = "${var.account_name}-agent-gateway"
  assume_role_policy = local.agent_trust
}

resource "aws_bedrock_inference_profile" "app" {
  region      = local.aws_region
  name        = "${var.account_name}-${local.region_codes[var.region]}"
  description = "The app's model access; its tags carry spend to the cost centre"
  model_source {
    copy_from = "arn:aws:bedrock:${local.aws_region}:${local.account_id}:inference-profile/${var.model_profile}"
  }
  tags = var.tags
}

resource "aws_bedrockagentcore_memory" "this" {
  region                = local.aws_region
  name                  = replace("${var.account_name}_${local.region_codes[var.region]}_memory", "-", "_")
  description           = "Short-term agent memory"
  event_expiry_duration = 30
  encryption_key_arn    = local.kms_key_arn
}

resource "aws_bedrockagentcore_gateway" "this" {
  region          = local.aws_region
  name            = "${var.account_name}-${local.region_codes[var.region]}-tools"
  description     = "Exposes only the app's approved tools"
  authorizer_type = "AWS_IAM"
  protocol_type   = "MCP"
  role_arn        = "arn:aws:iam::${local.account_id}:role/${var.account_name}-agent-gateway"
  kms_key_arn     = local.kms_key_arn
  depends_on      = [aws_iam_role.gateway]
}

resource "aws_bedrockagentcore_workload_identity" "agent" {
  for_each = toset(var.agents)
  region   = local.aws_region
  name     = "${var.account_name}-${each.key}"
}

resource "aws_bedrock_model_invocation_logging_configuration" "this" {
  region = local.aws_region
  logging_config {
    text_data_delivery_enabled      = true
    embedding_data_delivery_enabled = false
    image_data_delivery_enabled     = false
    video_data_delivery_enabled     = false
    s3_config {
      bucket_name = local.log_bucket
      key_prefix  = "bedrock/${local.account_id}"
    }
  }
}
