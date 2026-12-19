# CloudWatch cross-account observability: every account shares metrics, logs and traces with infra-observability.

data "terraform_remote_state" "org" {
  backend = "s3"
  config = {
    bucket       = var.state_bucket
    key          = "platform/aws/10-org.tfstate"
    region       = var.home_region
    use_lockfile = true
  }
}

locals {
  observability = data.terraform_remote_state.org.outputs.account_ids["infra-observability"]
  oam_stack_set = "lz-oam-link"
}

resource "aws_oam_sink" "this" {
  provider = aws.observability
  name     = "lz-${local.region_code}-sink"
}

resource "aws_oam_sink_policy" "this" {
  provider        = aws.observability
  sink_identifier = aws_oam_sink.this.arn
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = "*"
      Action    = ["oam:CreateLink", "oam:UpdateLink"]
      Resource  = "*"
      Condition = {
        "ForAllValues:StringEquals" = { "oam:ResourceTypes" = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace", "AWS::ApplicationInsights::Application", "AWS::InternetMonitor::Monitor"] }
        StringEquals                = { "aws:PrincipalOrgID" = local.org_id }
      }
    }]
  })
}

resource "aws_cloudformation_stack_set" "oam_link" {
  count            = local.create_global ? 1 : 0
  provider         = aws.management
  name             = local.oam_stack_set
  description      = "Links every account to the infra-observability sink in its region"
  permission_model = "SERVICE_MANAGED"
  call_as          = "SELF"
  parameters       = { SinkArn = "" }
  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }
  operation_preferences {
    failure_tolerance_percentage = 10
    max_concurrent_percentage    = 25
  }
  template_body = jsonencode({
    Parameters = { SinkArn = { Type = "String" } }
    Resources = {
      Link = {
        Type = "AWS::Oam::Link"
        Properties = {
          LabelTemplate  = "$AccountName"
          ResourceTypes  = ["AWS::CloudWatch::Metric", "AWS::Logs::LogGroup", "AWS::XRay::Trace"]
          SinkIdentifier = { Ref = "SinkArn" }
        }
      }
    }
  })
  lifecycle {
    ignore_changes = [administration_role_arn]
  }
}

resource "aws_cloudformation_stack_instances" "oam_link" {
  provider            = aws.management
  stack_set_name      = local.oam_stack_set
  regions             = [local.region]
  parameter_overrides = { SinkArn = aws_oam_sink.this.arn }
  deployment_targets {
    organizational_unit_ids = [data.terraform_remote_state.bootstrap.outputs.root_id]
  }
  depends_on = [aws_cloudformation_stack_set.oam_link, aws_oam_sink_policy.this]
}
