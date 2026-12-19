# Tool connectors in every account (docs/spec/tooling.md): one role per tool, trusted only by its vendor with an external ID. No keys.

locals {
  roles = { for k, c in var.connectors : "Role${replace(title(k), "-", "")}" => {
    Type = "AWS::IAM::Role"
    Properties = {
      RoleName           = "lz-tool-${k}"
      Description        = "${k} connector, managed by landing-zones"
      MaxSessionDuration = 3600
      AssumeRolePolicyDocument = {
        Version = "2012-10-17"
        Statement = [{
          Effect    = "Allow"
          Principal = { AWS = c.principal }
          Action    = "sts:AssumeRole"
          Condition = { StringEquals = { "sts:ExternalId" = c.external_id } }
        }]
      }
      ManagedPolicyArns = [for p in c.managed_policies : "arn:aws:iam::aws:policy/${p == "ViewOnlyAccess" ? "job-function/ViewOnlyAccess" : p}"]
      Tags              = [{ Key = "managed-by", Value = "landing-zones" }, { Key = "tool", Value = k }]
    }
  } }
  agents = { for k, pkg in var.server_agents : "Install${replace(title(k), "-", "")}" => {
    Type = "AWS::SSM::Association"
    Properties = {
      AssociationName    = "lz-agent-${k}"
      Name               = "AWS-ConfigureAWSPackage"
      ScheduleExpression = "rate(1 day)"
      Parameters         = { action = ["Install"], installationType = ["Uninstall and reinstall"], name = [pkg] }
      Targets            = [{ Key = "InstanceIds", Values = ["*"] }]
      ComplianceSeverity = "HIGH"
    }
  } }
}

resource "aws_cloudformation_stack_set" "connectors" {
  name             = "lz-tool-connectors"
  description      = "Tool connector roles in every account"
  permission_model = "SERVICE_MANAGED"
  call_as          = "SELF"
  capabilities     = ["CAPABILITY_NAMED_IAM"]
  template_body    = jsonencode({ AWSTemplateFormatVersion = "2010-09-09", Resources = local.roles })
  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }
  managed_execution {
    active = true
  }
  lifecycle {
    ignore_changes = [administration_role_arn]
  }
}

resource "aws_cloudformation_stack_set_instance" "connectors" {
  stack_set_name            = aws_cloudformation_stack_set.connectors.name
  stack_set_instance_region = var.home_region
  deployment_targets {
    organizational_unit_ids = var.target_ou_ids
  }
}

# EDR and vulnerability agents on every managed instance, reinstalled daily if missing.
resource "aws_cloudformation_stack_set" "agents" {
  count            = length(var.server_agents) > 0 ? 1 : 0
  name             = "lz-server-agents"
  description      = "Cortex XDR and Qualys agents on every managed instance"
  permission_model = "SERVICE_MANAGED"
  call_as          = "SELF"
  template_body    = jsonencode({ AWSTemplateFormatVersion = "2010-09-09", Resources = local.agents })
  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }
  managed_execution {
    active = true
  }
  lifecycle {
    ignore_changes = [administration_role_arn]
  }
}

resource "aws_cloudformation_stack_set_instance" "agents" {
  for_each                  = length(var.server_agents) > 0 ? toset(var.regions) : toset([])
  stack_set_name            = aws_cloudformation_stack_set.agents[0].name
  stack_set_instance_region = each.value
  deployment_targets {
    organizational_unit_ids = var.target_ou_ids
  }
}
