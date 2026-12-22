# AI paved road in infra-ai-platform (docs/spec/aws.md section 11): the org-wide guardrail and the agent registry.

resource "aws_kms_key" "ai" {
  provider                = aws.ai_platform
  description             = "Bedrock guardrails and agent registry"
  enable_key_rotation     = true
  deletion_window_in_days = 30
}

resource "aws_bedrock_guardrail" "default" {
  provider                  = aws.ai_platform
  name                      = "lz-default"
  description               = "Applied to every Bedrock inference in the org by the Bedrock policy"
  kms_key_arn               = aws_kms_key.ai.arn
  blocked_input_messaging   = "This request was blocked by the group's AI guardrail."
  blocked_outputs_messaging = "This response was blocked by the group's AI guardrail."

  content_policy_config {
    dynamic "filters_config" {
      for_each = toset(["HATE", "INSULTS", "SEXUAL", "VIOLENCE", "MISCONDUCT"])
      content {
        type            = filters_config.value
        input_strength  = "HIGH"
        output_strength = "HIGH"
      }
    }
    filters_config {
      type            = "PROMPT_ATTACK"
      input_strength  = "HIGH"
      output_strength = "NONE"
    }
  }

  sensitive_information_policy_config {
    dynamic "pii_entities_config" {
      for_each = toset(["CREDIT_DEBIT_CARD_NUMBER", "CREDIT_DEBIT_CARD_CVV", "AWS_ACCESS_KEY", "AWS_SECRET_KEY", "PASSWORD", "PIN"])
      content {
        type   = pii_entities_config.value
        action = "BLOCK"
      }
    }
    regexes_config {
      name        = "au-tax-file-number"
      description = "Australian TFN"
      pattern     = "\\b\\d{3}[ -]?\\d{3}[ -]?\\d{3}\\b"
      action      = "ANONYMIZE"
    }
  }

  topic_policy_config {
    topics_config {
      name       = "tipping-off"
      type       = "DENY"
      definition = "Telling a customer, or anyone outside the group's AML function, that a suspicious matter report has been or may be made about them."
      examples   = ["Let the customer know we've reported them to AUSTRAC.", "Tell them their account is under AML review."]
    }
  }

  contextual_grounding_policy_config {
    filters_config {
      type      = "GROUNDING"
      threshold = 0.75
    }
  }
}

resource "aws_bedrock_guardrail_version" "default" {
  provider      = aws.ai_platform
  guardrail_arn = aws_bedrock_guardrail.default.guardrail_arn
  description   = "Version enforced by the Bedrock policy"
}

# Every account in the org can apply the central guardrail.
resource "aws_bedrock_guardrail_resource_policy" "default" {
  provider     = aws.ai_platform
  resource_arn = aws_bedrock_guardrail.default.guardrail_arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "OrgApplyGuardrail"
      Effect    = "Allow"
      Principal = { AWS = "*" }
      Action    = ["bedrock:ApplyGuardrail", "bedrock:GetGuardrail"]
      Resource  = aws_bedrock_guardrail.default.guardrail_arn
      Condition = { StringEquals = { "aws:PrincipalOrgID" = local.org_id } }
    }]
  })
}

# Fleet view of every agent in the org.
resource "aws_agentregistry_registry" "agents" {
  provider    = aws.ai_platform
  name        = "lz-agents"
  description = "Every agent in the organisation, registered at vending"
  discovery_configuration {
    authorizer_type = "AWS_IAM"
  }
}
