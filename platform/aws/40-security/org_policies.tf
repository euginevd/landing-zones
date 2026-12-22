# Which accounts belong to which company, from the approved requests (decision aws/0028).
locals {
  request_schema = jsondecode(file("${path.module}/../../../requests/schemas/request.v1.json"))
  companies      = local.request_schema.properties.spec.properties.company.enum
  requests       = { for f in fileset("${path.module}/../../../requests/teams", "*.yaml") : trimsuffix(f, ".yaml") => yamldecode(file("${path.module}/../../../requests/teams/${f}")) }
  live_accounts  = { for a in data.aws_organizations_organization.this.accounts : a.name => a.id }

  # company => account name => ID, for AWS accounts that exist. A new account joins at the next apply of this layer.
  company_accounts = { for c in local.companies : c => merge([
    for app, r in local.requests : { for env in r.spec.environments : "${app}-${env}" => local.live_accounts["${app}-${env}"] if contains(keys(local.live_accounts), "${app}-${env}") }
    if r.spec.company == c && r.placement.cloud == "aws"
  ]...) }
  restricted_accounts = { for c, accounts in local.company_accounts : c => { for name, id in accounts : name => id if local.requests[split("-", name)[0]].spec.dataClass == "restricted" } }

  company_perimeters = { for c, accounts in local.restricted_accounts : "lz-rcp-perimeter-${c}" => {
    type        = "RESOURCE_CONTROL_POLICY"
    description = "GR-12 company perimeter: only ${c} and platform accounts reach ${c}'s Restricted data"
    # Minified and sorted, so the plan only changes when an account does.
    content = jsonencode(jsondecode(templatefile("${local.guardrails}/rcp-company-perimeter.json.tftpl", {
      trusted_accounts = sort(distinct(concat(values(local.company_accounts[c]), values(local.account_ids), [data.aws_organizations_organization.this.master_account_id])))
    })))
    targets = var.enforce_company_perimeter ? accounts : {}
  } if length(accounts) > 0 }
}

locals {
  tag_keys = [
    { key = "app-code", values = [] },
    { key = "environment", values = ["sbx", "dev", "test", "prod"] },
    { key = "owner", values = [] },
    { key = "company", values = concat(local.companies, ["group"]) },
    { key = "cost-centre", values = [] },
    { key = "data-classification", values = ["public", "internal", "confidential", "restricted"] },
    { key = "criticality", values = ["critical", "important", "standard"] },
  ]
  tag_enforced_for = [
    "ec2:instance", "ec2:volume", "ec2:vpc", "ec2:subnet", "ec2:security-group", "s3:bucket", "rds:db",
    "lambda:function", "dynamodb:table", "kms:key", "ecs:cluster", "eks:cluster", "elasticloadbalancing:loadbalancer",
    "secretsmanager:secret", "sns:topic", "sqs:queue", "bedrock-agentcore:runtime",
  ]
  # Transitional gets detective controls only until its accounts move out (docs/spec/aws.md section 10).
  non_sandbox_ous = { for k, v in local.ou_ids : k => v if !contains(["sandbox", "workloads", "transitional"], k) }

  policies = merge(local.company_perimeters, {
    # --- Day one ---
    "lz-scp-baseline" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-01 allowed regions, GR-06 logs can't be turned off, GR-09 no long-lived keys, no leaving the org"
      content = templatefile("${local.guardrails}/scp-baseline.json.tftpl", {
        allowed_regions = var.regions
        exempt_roles    = ["arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:role/lz-break-glass", "arn:aws:iam::*:role/aws-service-role/*"]
      })
      targets = { root = local.root_id }
    }
    "lz-scp-network" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-02 no direct internet: internet gateways and public IPs only in infra-network"
      content = templatefile("${local.guardrails}/scp-network.json.tftpl", {
        network_accounts = [local.account_ids["infra-network"]]
        exempt_roles     = ["arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:role/lz-break-glass"]
      })
      targets = { root = local.root_id }
    }
    "lz-scp-pipeline-only" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-05 only the pipeline writes, outside Sandbox; deploy identities can't change their own trust or permissions; team roles stay inside the vended boundary"
      # Minified: with the app-role statements, the pretty-printed policy passes the 5,120-character SCP limit.
      content = jsonencode(jsondecode(templatefile("${local.guardrails}/scp-pipeline-only.json.tftpl", {
        writer_roles         = var.deploy_role_patterns
        identity_admins      = var.identity_admin_roles
        admin_policies       = [for a in ["AdministratorAccess", "AdministratorAccess-*", "PowerUserAccess", "IAMFullAccess", "job-function/*"] : "arn:aws:iam::aws:policy/${a}"]
        protected_identities = ["arn:aws:iam::*:role/*-deploy", "arn:aws:iam::*:role/*-plan", "arn:aws:iam::*:role/lz-*", "arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:oidc-provider/*"]
      })))
      targets = local.non_sandbox_ous
    }
    "lz-scp-data-residency" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-08 customer data stays in Australia; attached to restricted-class accounts at vending"
      content = templatefile("${local.guardrails}/scp-data-residency.json.tftpl", {
        australian_regions = var.australian_regions
        exempt_roles       = ["arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:role/lz-break-glass"]
      })
      targets = {}
    }
    "lz-declarative-ec2" = {
      type        = "DECLARATIVE_POLICY_EC2"
      description = "GR-02 VPC Block Public Access bidirectional, IMDSv2, serial console off, image and snapshot sharing blocked, allowed images"
      content     = templatefile("${local.guardrails}/declarative-ec2.json.tftpl", { image_providers = concat(var.image_providers, [local.account_ids["infra-shared-services"]]) })
      targets     = { root = local.root_id }
    }
    "lz-tag-policy" = {
      type        = "TAG_POLICY"
      description = "GR-07 the seven required tags, with allowed values"
      content     = templatefile("${local.guardrails}/tag-policy.json.tftpl", { tags = local.tag_keys, enforced_for = local.tag_enforced_for })
      targets     = { root = local.root_id }
    }
    "lz-s3-policy" = {
      type        = "S3_POLICY"
      description = "GR-03 S3 Block Public Access on every account"
      content     = file("${local.guardrails}/s3-policy.json")
      targets     = { root = local.root_id }
    }
    "lz-ai-opt-out" = {
      type        = "AISERVICES_OPT_OUT_POLICY"
      description = "AWS may not use the group's data to improve its AI services"
      content     = file("${local.guardrails}/ai-opt-out.json")
      targets     = { root = local.root_id }
    }
    "lz-securityhub-policy" = {
      type        = "SECURITYHUB_POLICY"
      description = "Security Hub on in every account and allowed region"
      content     = templatefile("${local.guardrails}/securityhub-policy.json.tftpl", { regions = var.regions })
      targets     = { root = local.root_id }
    }
    "lz-inspector-policy" = {
      type        = "INSPECTOR_POLICY"
      description = "Inspector scanning on in every account and allowed region"
      content     = templatefile("${local.guardrails}/inspector-policy.json.tftpl", { regions = var.regions })
      targets     = { root = local.root_id }
    }
    "lz-upgrade-rollout" = {
      type        = "UPGRADE_ROLLOUT_POLICY"
      description = "Automatic upgrades land in non-prod before prod"
      content     = file("${local.guardrails}/upgrade-rollout-policy.json")
      targets     = { root = local.root_id }
    }
    "lz-chatbot" = {
      type        = "CHATBOT_POLICY"
      description = "Chat applications: Microsoft Teams only"
      content     = file("${local.guardrails}/chatbot-policy.json")
      targets     = { root = local.root_id }
    }
    "lz-chatbot-prod" = {
      type        = "CHATBOT_POLICY"
      description = "No chat application access to prod"
      content     = file("${local.guardrails}/chatbot-policy-prod.json")
      targets     = { prod = local.ou_ids["workloads_prod"] }
    }
    "lz-scp-ai" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-13 approved models only, Bedrock only through VPC endpoints or AWS services, guardrails can't be removed"
      content = templatefile("${local.guardrails}/scp-ai.json.tftpl", {
        approved_model_arns = var.approved_model_arns
        exempt_roles        = ["arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:role/lz-break-glass"]
        # AgentCore Evaluations calls a custom judge as this role from outside the VPC (decision aws/0023).
        service_judge_roles = ["arn:aws:iam::*:role/*-evaluations"]
      })
      targets = { root = local.root_id }
    }
    "lz-scp-ai-kill-switch" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-13 AI kill switch: stops model, agent and tool calls in suspended accounts"
      content     = templatefile("${local.guardrails}/scp-ai-kill-switch.json.tftpl", { exempt_roles = ["arn:aws:iam::*:role/lz-break-glass"] })
      targets     = { for id in var.ai_suspended_accounts : "account-${id}" => id }
    }
    "lz-scp-recovery-isolation" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "Clean recovery: sec-recovery can't join, peer or share into any other network"
      content     = templatefile("${local.guardrails}/scp-recovery-isolation.json.tftpl", { exempt_roles = ["arn:aws:iam::*:role/lz-break-glass"] })
      targets     = { recovery = local.account_ids["sec-recovery"] }
    }
    "lz-scp-approved-services" = {
      type        = "SERVICE_CONTROL_POLICY"
      description = "GR-10 TLS on load balancers, GR-11 approved services only"
      content = templatefile("${local.guardrails}/scp-approved-services.json.tftpl", {
        approved_services = distinct(var.approved_services)
        exempt_roles      = ["arn:aws:iam::*:role/AWSControlTowerExecution", "arn:aws:iam::*:role/lz-break-glass"]
      })
      targets = { root = local.root_id } # Promoted from Policy Staging at step 13; the root is now at the five-SCP limit.
    }
    "lz-rcp-log-protection" = {
      type        = "RESOURCE_CONTROL_POLICY"
      description = "GR-06 nobody deletes log files from the Control Tower log buckets"
      content     = templatefile("${local.guardrails}/rcp-log-protection.json.tftpl", { buckets = ["aws-controltower-logs-*", "aws-controltower-s3-access-logs-*"] })
      targets     = { security = local.ou_ids["security"] } # Control Tower's own controls cover the bucket; this covers the objects in it.
    }
    # --- Phase two: Policy Staging first, in audit, then promoted ---
    "lz-rcp-data-perimeter" = {
      type        = "RESOURCE_CONTROL_POLICY"
      description = "GR-10 TLS 1.2+ and GR-12 data perimeter: only our identities reach our resources"
      content     = templatefile("${local.guardrails}/rcp-data-perimeter.json.tftpl", { org_id = local.org_id })
      targets     = { policy_staging = local.ou_ids["policy_staging"] }
    }
    "lz-bedrock-policy" = {
      type        = "BEDROCK_POLICY"
      description = "GR-13 org-wide Bedrock guardrail on every inference"
      content = templatefile("${local.guardrails}/bedrock-policy.json.tftpl", {
        region            = var.home_region
        guardrail_arn     = aws_bedrock_guardrail.default.guardrail_arn
        guardrail_version = aws_bedrock_guardrail_version.default.version
      })
      targets = { root = local.root_id }
    }
  })

  attachments = merge([
    for name, p in local.policies : { for t, id in p.targets : "${name}|${t}" => { policy = name, target = id } }
  ]...)
}

resource "aws_organizations_policy" "this" {
  for_each    = local.policies
  name        = each.key
  description = each.value.description
  type        = each.value.type
  content     = each.value.content
}

resource "aws_organizations_policy_attachment" "this" {
  for_each  = local.attachments
  policy_id = aws_organizations_policy.this[each.value.policy].id
  target_id = each.value.target
}

# Control Tower's managed controls first, on Workloads, before the custom guardrails above.
data "aws_partition" "current" {}

resource "aws_controltower_control" "workloads" {
  for_each           = toset(var.control_tower_controls)
  control_identifier = "arn:${data.aws_partition.current.partition}:controltower:${var.home_region}::control/${each.value}"
  target_identifier  = data.terraform_remote_state.org.outputs.ou_arns["workloads"]
}
