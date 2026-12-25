# The inspection firewall: AWS Network Firewall by default, Palo Alto Cloud NGFW when chosen.

locals {
  native = var.firewall_vendor == "native"

  # AZ => firewall endpoint ID, whichever vendor is in place.
  firewall_endpoints = local.native ? {
    for s in try(aws_networkfirewall_firewall.this[0].firewall_status[0].sync_states, []) :
    s.availability_zone => s.attachment[0].endpoint_id
    } : {
    for i, az in var.azs : az => aws_vpc_endpoint.ngfw[i].id
  }
}

# Group key for the firewall's configuration and its logs (GR-04).
data "aws_caller_identity" "this" {}

resource "aws_kms_key" "firewall" {
  count                   = local.native ? 1 : 0
  region                  = var.region
  description             = "${local.name} network firewall and its logs"
  enable_key_rotation     = true
  deletion_window_in_days = 30
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      { Sid = "Root", Effect = "Allow", Principal = { AWS = "arn:aws:iam::${data.aws_caller_identity.this.account_id}:root" }, Action = "kms:*", Resource = "*" },
      {
        Sid       = "FirewallLogs"
        Effect    = "Allow"
        Principal = { Service = "logs.${var.region}.amazonaws.com" }
        Action    = ["kms:Encrypt", "kms:Decrypt", "kms:ReEncrypt*", "kms:GenerateDataKey*", "kms:DescribeKey"]
        Resource  = "*"
        Condition = { ArnLike = { "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:${var.region}:${data.aws_caller_identity.this.account_id}:log-group:/lz/network-firewall/*" } }
      },
    ]
  })
}

resource "aws_networkfirewall_rule_group" "egress" {
  count    = local.native ? 1 : 0
  region   = var.region
  name     = "${local.name}-egress-allow"
  type     = "STATEFUL"
  capacity = 200
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  rule_group {
    # The same scope the service falls back to, written down so this wide list never covers a team network.
    rule_variables {
      ip_sets {
        key = "HOME_NET"
        ip_set {
          definition = [local.vpcs.inspection]
        }
      }
    }
    rules_source {
      rules_source_list {
        generated_rules_type = "ALLOWLIST"
        target_types         = ["TLS_SNI", "HTTP_HOST"]
        targets              = var.egress_allowed_domains
      }
    }
    stateful_rule_options {
      rule_order = "STRICT_ORDER"
    }
  }
}

# Team networks reach the shared endpoints through this firewall (decision aws/0027), which drops what no rule passes.
resource "aws_networkfirewall_rule_group" "endpoints" {
  count    = local.native ? 1 : 0
  region   = var.region
  name     = "${local.name}-shared-endpoints"
  type     = "STATEFUL"
  capacity = 10
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  rule_group {
    rule_variables {
      ip_sets {
        key = "TEAMS"
        ip_set {
          definition = var.team_cidrs
        }
      }
      ip_sets {
        key = "ENDPOINTS"
        ip_set {
          definition = [local.vpcs.endpoints]
        }
      }
    }
    rules_source {
      rules_string = "pass tcp $TEAMS any -> $ENDPOINTS 443 (msg:\"shared endpoints\"; sid:1000801; rev:1;)"
    }
    stateful_rule_options {
      rule_order = "STRICT_ORDER"
    }
  }
}

resource "aws_networkfirewall_firewall_policy" "this" {
  count  = local.native ? 1 : 0
  region = var.region
  name   = "${local.name}-policy"
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  firewall_policy {
    stateless_default_actions          = ["aws:forward_to_sfe"]
    stateless_fragment_default_actions = ["aws:forward_to_sfe"]
    stateful_default_actions           = ["aws:drop_established", "aws:alert_established"]
    stateful_engine_options {
      rule_order = "STRICT_ORDER"
    }
    stateful_rule_group_reference {
      priority     = 100
      resource_arn = aws_networkfirewall_rule_group.egress[0].arn
    }
    stateful_rule_group_reference {
      priority     = 200
      resource_arn = aws_networkfirewall_rule_group.app_egress[0].arn
    }
    stateful_rule_group_reference {
      priority     = 300
      resource_arn = aws_networkfirewall_rule_group.endpoints[0].arn
    }
    stateful_rule_group_reference {
      priority     = 400
      resource_arn = aws_networkfirewall_rule_group.on_prem[0].arn
    }
  }
}

resource "aws_networkfirewall_firewall" "this" {
  count                    = local.native ? 1 : 0
  region                   = var.region
  name                     = "${local.name}-inspection"
  vpc_id                   = aws_vpc.this["inspection"].id
  firewall_policy_arn      = aws_networkfirewall_firewall_policy.this[0].arn
  delete_protection        = true
  subnet_change_protection = true
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  dynamic "subnet_mapping" {
    for_each = range(2)
    content {
      subnet_id = aws_subnet.this["firewall-${subnet_mapping.value}"].id
    }
  }
}

resource "aws_cloudwatch_log_group" "firewall" {
  for_each          = local.native ? toset(["alert", "flow"]) : toset([])
  region            = var.region
  name              = "/lz/network-firewall/${var.region_code}/${each.key}"
  retention_in_days = var.log_retention_days
  kms_key_id        = aws_kms_key.firewall[0].arn
}

resource "aws_networkfirewall_logging_configuration" "this" {
  count        = local.native ? 1 : 0
  region       = var.region
  firewall_arn = aws_networkfirewall_firewall.this[0].arn
  logging_configuration {
    dynamic "log_destination_config" {
      for_each = aws_cloudwatch_log_group.firewall
      content {
        log_destination      = { logGroup = log_destination_config.value.name }
        log_destination_type = "CloudWatchLogs"
        log_type             = upper(log_destination_config.key)
      }
    }
  }
}

# Palo Alto Cloud NGFW: one Gateway Load Balancer endpoint per AZ into the NGFW service.
resource "aws_vpc_endpoint" "ngfw" {
  count             = local.native ? 0 : 2
  region            = var.region
  vpc_id            = aws_vpc.this["inspection"].id
  service_name      = var.ngfw_endpoint_service_name
  vpc_endpoint_type = "GatewayLoadBalancer"
  subnet_ids        = [aws_subnet.this["firewall-${count.index}"].id]
  tags              = { Name = "${local.name}-ngfw-${count.index}" }

  lifecycle {
    precondition {
      condition     = var.ngfw_endpoint_service_name != null
      error_message = "Set ngfw_endpoint_service_name when firewall_vendor is paloalto."
    }
  }
}
