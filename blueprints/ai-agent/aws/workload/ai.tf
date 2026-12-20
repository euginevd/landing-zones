# Agent runtime pieces (docs/spec/aws.md section 11): a private model profile, memory, tool gateway with its policy
# engine, invocation logs and Transaction Search.
# Agent roles and workload identities are the team repo's, inside the boundary in boundary.tf (decision aws/0021).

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
  # Every region's tools gateway and policy engine in this account; IDs are the name plus a 10-character suffix.
  tools_gateways = "arn:aws:bedrock-agentcore:*:${local.account_id}:gateway/${var.account_name}-*-tools-*"
  tools_engines  = "arn:aws:bedrock-agentcore:*:${local.account_id}:policy-engine/${replace(var.account_name, "-", "_")}_*_tools_policy-*"
  # Prod fails closed from its first apply; other environments log denials until the team has checked them.
  gateway_policy_mode = coalesce(var.gateway_policy_mode, var.environment == "prod" ? "ENFORCE" : "LOG_ONLY")
  log_bucket          = "lz-log-archive-${local.region_codes[var.region]}-${data.terraform_remote_state.bootstrap.outputs.core_account_ids["sec-log-archive"]}"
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
  policy_engine_configuration {
    arn  = aws_bedrockagentcore_policy_engine.tools.policy_engine_arn
    mode = local.gateway_policy_mode
  }
  depends_on = [aws_iam_role.gateway, aws_iam_role_policy.gateway_policy_engine]
}

# Cedar at the gateway (decision aws/0023): the team writes the policies, the platform owns the engine and its mode.
resource "aws_bedrockagentcore_policy_engine" "tools" {
  region             = local.aws_region
  name               = replace("${var.account_name}_${local.region_codes[var.region]}_tools_policy", "-", "_")
  description        = "Cedar policies for the app's tool gateway"
  encryption_key_arn = local.kms_key_arn
  tags               = var.tags
}

resource "aws_iam_role_policy" "gateway_policy_engine" {
  count = var.account_level ? 1 : 0
  name  = "policy-engine"
  role  = aws_iam_role.gateway[0].name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "ReadEngine", Effect = "Allow", Action = "bedrock-agentcore:GetPolicyEngine", Resource = local.tools_engines },
      {
        Sid      = "AuthorizeToolCalls"
        Effect   = "Allow"
        Action   = ["bedrock-agentcore:AuthorizeAction", "bedrock-agentcore:PartiallyAuthorizeActions"]
        Resource = [local.tools_engines, local.tools_gateways]
      },
    ]
  })
}

# The deploy role writes policies into the engine and targets onto the gateway, but can't detach, relax or delete them.
resource "aws_iam_role_policy" "deploy_policy_engine" {
  count = var.account_level ? 1 : 0
  name  = "platform-gateway-and-policy-engine"
  role  = "${var.account_name}-deploy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid      = "LeaveGatewayAndEngineAlone"
      Effect   = "Deny"
      Action   = ["bedrock-agentcore:UpdateGateway", "bedrock-agentcore:DeleteGateway", "bedrock-agentcore:UpdatePolicyEngine", "bedrock-agentcore:DeletePolicyEngine"]
      Resource = [local.tools_engines, local.tools_gateways]
    }]
  })
  depends_on = [module.baseline]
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

# Transaction Search (decision aws/0023): X-Ray sends spans to aws/spans, which AgentCore Observability and online
# evaluation read. Only the indexed share costs extra; every span still lands in the log group.
resource "aws_cloudwatch_log_resource_policy" "transaction_search" {
  region      = local.aws_region
  policy_name = "TransactionSearchAccess"
  policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "TransactionSearchXRayAccess"
      Effect    = "Allow"
      Principal = { Service = "xray.amazonaws.com" }
      Action    = "logs:PutLogEvents"
      Resource = [
        "arn:aws:logs:${local.aws_region}:${local.account_id}:log-group:aws/spans:*",
        "arn:aws:logs:${local.aws_region}:${local.account_id}:log-group:/aws/application-signals/data:*",
      ]
      Condition = {
        ArnLike      = { "aws:SourceArn" = "arn:aws:xray:${local.aws_region}:${local.account_id}:*" }
        StringEquals = { "aws:SourceAccount" = local.account_id }
      }
    }]
  })
}

resource "aws_xray_trace_segment_destination" "this" {
  region      = local.aws_region
  destination = "CloudWatchLogs"
  depends_on  = [aws_cloudwatch_log_resource_policy.transaction_search]
}

resource "aws_xray_indexing_rule" "default" {
  region = local.aws_region
  name   = "Default"
  rule {
    probabilistic {
      desired_sampling_percentage = var.trace_index_percent
    }
  }
  depends_on = [aws_xray_trace_segment_destination.this]
}
