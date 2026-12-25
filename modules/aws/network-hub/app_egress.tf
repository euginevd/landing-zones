# The approved way out for team networks (decision aws/0033): one prefix list per destination holds the app networks allowed
# to reach it, and the firewall passes only those networks to that destination's hosts. Vending adds and removes the entries.

locals {
  private_ranges   = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
  destination_keys = { for name in keys(var.app_destinations) : name => upper(replace(name, "-", "_")) }
  destination_hosts = flatten([for name in sort(keys(var.app_destinations)) : [
    for host in var.app_destinations[name] : { name = name, host = host }
  ]])
  app_egress_rules = concat(
    [for i, d in local.destination_hosts :
      "pass tls @${local.destination_keys[d.name]} any -> !$INTERNAL 443 (msg:\"${d.name}\"; flow:to_server, established; tls.sni; content:\"${d.host}\"; startswith; endswith; nocase; sid:${1000001 + i}; rev:1;)"
    ],
    # The policy's default drops established connections only, so UDP and ping need their own rules.
    [for i, proto in ["udp", "icmp"] :
      "drop ${proto} $INTERNAL any -> !$INTERNAL any (msg:\"no ${proto} to the internet\"; sid:${1000901 + i}; rev:1;)"
    ],
  )
}

resource "aws_ec2_managed_prefix_list" "app_destination" {
  for_each       = var.app_destinations
  region         = var.region
  name           = "${local.name}-to-${each.key}"
  address_family = "IPv4"
  max_entries    = 100
  tags           = { Name = "${local.name}-to-${each.key}" }
}

resource "aws_networkfirewall_rule_group" "app_egress" {
  count    = local.native ? 1 : 0
  region   = var.region
  name     = "${local.name}-app-egress"
  type     = "STATEFUL"
  capacity = 100
  encryption_configuration {
    type   = "CUSTOMER_KMS"
    key_id = aws_kms_key.firewall[0].arn
  }
  rule_group {
    rule_variables {
      ip_sets {
        key = "INTERNAL"
        ip_set {
          definition = local.private_ranges
        }
      }
    }
    reference_sets {
      dynamic "ip_set_references" {
        for_each = aws_ec2_managed_prefix_list.app_destination
        content {
          key = local.destination_keys[ip_set_references.key]
          ip_set_reference {
            reference_arn = ip_set_references.value.arn
          }
        }
      }
    }
    rules_source {
      rules_string = join("\n", local.app_egress_rules)
    }
    stateful_rule_options {
      rule_order = "STRICT_ORDER"
    }
  }
}
