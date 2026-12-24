# Agent runtime pieces (docs/spec/aws.md section 11): memory, a tool gateway with its policy
# engine, invocation logs and Transaction Search.
# Agent roles and workload identities are the team repo's, inside the boundary in boundary.tf (decision aws/0021), and so
# are its model profiles, inside the tag rules below (decision aws/0026).

locals {
  # Every region's tools gateway and policy engine in this account; IDs are the name plus a 10-character suffix.
  tools_gateways = "arn:aws:bedrock-agentcore:*:${local.account_id}:gateway/${var.account_name}-*-tools-*"
  tools_engines  = "arn:aws:bedrock-agentcore:*:${local.account_id}:policy-engine/${replace(var.account_name, "-", "_")}_*_tools_policy-*"
  # Prod fails closed from its first apply; other environments log denials until the team has checked them.
  gateway_policy_mode = coalesce(var.gateway_policy_mode, var.environment == "prod" ? "ENFORCE" : "LOG_ONLY")
  # The tags that carry model spend to its owner, and the name each takes in a statement ID.
  profile_cost_tags = { app-code = "AppCode", cost-centre = "CostCentre", environment = "Environment" }
  model_profiles    = "arn:aws:bedrock:*:${local.account_id}:application-inference-profile/*"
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

# The team repo makes its own model profiles (decision aws/0026). The deploy role already has the right to; this refuses one
# without the account's own cost tags, and stops them being changed or taken off later. One statement per tag, because IAM
# joins the keys inside a condition with AND. IAM has no key for a profile's name, so OPA checks the prefix on the plan.
resource "aws_iam_role_policy" "deploy_model_profiles" {
  count = var.account_level ? 1 : 0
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
  depends_on = [module.base]
}

resource "aws_bedrock_model_invocation_logging_configuration" "this" {
  region = local.aws_region
  logging_config {
    text_data_delivery_enabled      = true
    embedding_data_delivery_enabled = false
    image_data_delivery_enabled     = false
    video_data_delivery_enabled     = false
    dynamic "s3_config" {
      for_each = local.logs_copied ? [] : [1]
      content {
        bucket_name = local.log_bucket
        key_prefix  = "bedrock/${local.account_id}"
      }
    }
    dynamic "cloudwatch_config" {
      for_each = aws_cloudwatch_log_group.model_calls
      content {
        log_group_name = cloudwatch_config.value.name
        role_arn       = aws_iam_role.model_calls[0].arn
      }
    }
  }
  depends_on = [aws_iam_role_policy.model_calls]
}

# Bedrock only logs inside its own region, and Singapore has no log archive. So there it writes to CloudWatch, which copies
# each call to the archive account in Sydney as it arrives and drops this one after a day (decision 0084).
resource "aws_cloudwatch_log_group" "model_calls" {
  count             = local.logs_copied ? 1 : 0
  region            = local.aws_region
  name              = "/lz/bedrock/${var.account_name}"
  retention_in_days = 1
  kms_key_id        = local.kms_key_arn
  tags              = var.tags
}

resource "aws_iam_role" "model_calls" {
  count = local.logs_copied ? 1 : 0
  name  = "${var.account_name}-${local.region_codes[var.region]}-model-call-logs"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "bedrock.amazonaws.com" }
      Action    = "sts:AssumeRole"
      Condition = {
        StringEquals = { "aws:SourceAccount" = local.account_id }
        ArnLike      = { "aws:SourceArn" = "arn:aws:bedrock:${local.aws_region}:${local.account_id}:*" }
      }
    }]
  })
}

resource "aws_iam_role_policy" "model_calls" {
  count = local.logs_copied ? 1 : 0
  name  = "write-model-call-logs"
  role  = aws_iam_role.model_calls[0].id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["logs:CreateLogStream", "logs:PutLogEvents"]
      Resource = "arn:aws:logs:${local.aws_region}:${local.account_id}:log-group:/lz/bedrock/${var.account_name}:log-stream:aws/bedrock/modelinvocations"
    }]
  })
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
