# On-premises to an app (decision aws/0034): the firewall passes 443 from the on-premises networks to the apps on this list,
# and no others. Vending adds and removes the entries.

resource "aws_ec2_managed_prefix_list" "on_prem" {
  region         = var.region
  name           = "${local.name}-from-on-premises"
  address_family = "IPv4"
  max_entries    = 100
  tags           = { Name = "${local.name}-from-on-premises" }
}

resource "aws_networkfirewall_rule_group" "on_prem" {
  count    = local.native ? 1 : 0
  region   = var.region
  name     = "${local.name}-from-on-premises"
  type     = "STATEFUL"
  capacity = 10
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  rule_group {
    rule_variables {
      ip_sets {
        key = "ONPREM"
        ip_set {
          definition = var.onprem_cidrs
        }
      }
    }
    reference_sets {
      ip_set_references {
        key = "ONPREM_APPS"
        ip_set_reference {
          reference_arn = aws_ec2_managed_prefix_list.on_prem.arn
        }
      }
    }
    rules_source {
      rules_string = "pass tcp $ONPREM any -> @ONPREM_APPS 443 (msg:\"on-premises to an app\"; sid:1000811; rev:1;)"
    }
    stateful_rule_options {
      rule_order = "STRICT_ORDER"
    }
  }
}
