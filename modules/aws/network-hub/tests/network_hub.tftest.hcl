mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  region           = "ap-southeast-2"
  region_code      = "syd"
  azs              = ["ap-southeast-2a", "ap-southeast-2b"]
  shared_cidr      = "10.68.0.0/15"
  onprem_cidrs     = ["10.0.0.0/12", "10.16.0.0/12", "172.16.0.0/12"]
  team_cidrs       = ["10.64.0.0/15", "10.66.0.0/15"]
  core_network_id  = "core-network-0mock0000000000001"
  core_network_arn = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
  dx_gateway_id    = "11111111-2222-3333-4444-555555555555"
  org_arn          = "arn:aws:organizations::111111111111:organization/o-reef000001"
  dns_forwarders   = { "corp.reef.example.com" = ["10.0.0.10", "10.16.0.10"] }
  direct_connect = {
    location          = "EqSY3"
    bandwidth         = "10Gbps"
    macsec_secret_arn = "arn:aws:secretsmanager:ap-southeast-2:200000000011:secret:lz-dx-macsec-AbCdEf"
    vlan              = 101
    customer_asn      = 65010
    vpn_peer_ip       = "203.0.113.10"
  }
}

run "native_hub" {
  command = plan

  assert {
    condition     = output.vpc_cidrs.inspection == "10.68.0.0/20" && output.vpc_cidrs.endpoints == "10.68.16.0/20"
    error_message = "Hub VPCs must be carved from the region's shared range."
  }
  assert {
    condition     = aws_internet_gateway.this.tags["lz-network-hub"] == "true"
    error_message = "The hub internet gateway must carry the tag the network SCP allows."
  }
  assert {
    condition     = length(aws_networkfirewall_firewall.this) == 1 && length(aws_vpc_endpoint.ngfw) == 0
    error_message = "native uses AWS Network Firewall."
  }
  assert {
    condition     = aws_networkmanager_vpc_attachment.inspection.tags["lz-function"] == "inspection" && aws_networkmanager_vpc_attachment.inspection.options[0].appliance_mode_support
    error_message = "The inspection VPC joins the inspection function group with appliance mode."
  }
  assert {
    condition     = aws_dx_connection.this[0].encryption_mode == "must_encrypt"
    error_message = "Direct Connect must be MACsec encrypted."
  }
  assert {
    condition     = aws_networkmanager_site_to_site_vpn_attachment.this["onprem"].tags.segment == "hybrid"
    error_message = "The backup VPN lands in the hybrid segment."
  }
  assert {
    condition     = aws_ram_principal_association.dns.principal == var.org_arn
    error_message = "The DNS profile is shared with the whole organisation."
  }
}

# A private zone under the wrong name resolves nothing, and agents couldn't pull images or call their tools.
run "endpoint_names_resolve" {
  command = plan

  assert {
    condition     = aws_route53_zone.endpoint["ecr.api"].name == "api.ecr.ap-southeast-2.amazonaws.com" && aws_route53_zone.endpoint["ecr.dkr"].name == "dkr.ecr.ap-southeast-2.amazonaws.com"
    error_message = "ECR's DNS names are the service name turned around."
  }
  assert {
    condition     = aws_route53_record.endpoint["ecr.dkr"].name == "*" && aws_route53_record.endpoint["bedrock-agentcore.gateway"].name == "*"
    error_message = "Registries and gateways have their own ID in front of the name."
  }
  assert {
    condition     = aws_route53_zone.endpoint["kms"].name == "kms.ap-southeast-2.amazonaws.com" && aws_route53_record.endpoint["kms"].name == ""
    error_message = "Other services resolve at their own name."
  }
  assert {
    condition     = aws_vpc_endpoint.interface["bedrock-agentcore-control"].service_name == "com.amazonaws.ap-southeast-2.bedrock-agentcore-control" && aws_route53_zone.endpoint["bedrock-agentcore-control"].name == "bedrock-agentcore-control.ap-southeast-2.amazonaws.com"
    error_message = "The AgentCore control plane is reachable privately, so app pipelines can manage Runtime, Gateway and Policy from inside the VPC."
  }
  assert {
    condition     = aws_route53_zone.endpoint["execute-api"].name == "execute-api.ap-southeast-2.amazonaws.com" && aws_route53_record.endpoint["execute-api"].name == "*"
    error_message = "Private API Gateway APIs resolve as <api-id>.execute-api through the shared endpoint."
  }
  assert {
    condition     = alltrue([for s in ["cognito-idp", "textract"] : aws_route53_zone.endpoint[s].name == "${s}.ap-southeast-2.amazonaws.com"])
    error_message = "Apps check sign-in tokens and read documents without leaving the network."
  }
}

run "paloalto_hub" {
  command = plan

  variables {
    firewall_vendor            = "paloalto"
    ngfw_endpoint_service_name = "com.amazonaws.vpce.ap-southeast-2.vpce-svc-0mock000000000001"
    direct_connect             = null
    cloud_vpn_peers            = { azure = { ip = "203.0.113.20", asn = 65515 } }
  }

  assert {
    condition     = length(aws_networkfirewall_firewall.this) == 0 && length(aws_vpc_endpoint.ngfw) == 2
    error_message = "paloalto uses a Cloud NGFW endpoint per AZ."
  }
  assert {
    condition     = output.vpn_peers == ["azure"]
    error_message = "Cloud IPsec fallback must attach when listed."
  }
}

run "paloalto_needs_service" {
  command = plan

  variables {
    firewall_vendor = "paloalto"
  }

  expect_failures = [aws_vpc_endpoint.ngfw]
}

# Decision aws/0033: a team network reaches only the exact hosts behind the destinations approved for it.
run "approved_destinations" {
  command = plan

  assert {
    condition     = strcontains(aws_networkfirewall_rule_group.app_egress[0].rule_group[0].rules_source[0].rules_string, "pass tls @GITHUB any -> !$INTERNAL 443 (msg:\"github\"; flow:to_server, established; tls.sni; content:\"api.github.com\"; startswith; endswith;")
    error_message = "Each rule passes one destination's networks to one exact host."
  }
  assert {
    condition     = one(aws_networkfirewall_rule_group.egress[0].rule_group[0].rule_variables[0].ip_sets).ip_set[0].definition == toset(["10.68.0.0/20"])
    error_message = "The hub's own wide list must not cover team networks."
  }
  assert {
    condition     = jsonencode(sort(keys(var.app_destinations))) == jsonencode(sort(jsondecode(file("../../../requests/schemas/request.v1.json")).properties.spec.properties.network.properties.destinations.items.enum))
    error_message = "The request schema offers exactly the destinations the hub knows."
  }
}

# Decision aws/0027: every path between accounts is inspected, so the shared endpoints need a rule of their own.
run "shared_endpoints_pass" {
  command = plan

  assert {
    condition     = strcontains(aws_networkfirewall_rule_group.endpoints[0].rule_group[0].rules_source[0].rules_string, "pass tcp $TEAMS any -> $ENDPOINTS 443 (")
    error_message = "Team networks must reach the shared endpoints, on 443 only."
  }
  assert {
    condition     = { for s in aws_networkfirewall_rule_group.endpoints[0].rule_group[0].rule_variables[0].ip_sets : s.key => s.ip_set[0].definition } == { TEAMS = toset(var.team_cidrs), ENDPOINTS = toset(["10.68.16.0/20"]) }
    error_message = "The rule covers team networks and the endpoints VPC, nothing wider."
  }
}

# Decision aws/0034: on-premises reaches only the apps that ask.
run "on_premises_reaches_listed_apps" {
  command = plan

  assert {
    condition     = strcontains(aws_networkfirewall_rule_group.on_prem[0].rule_group[0].rules_source[0].rules_string, "pass tcp $ONPREM any -> @ONPREM_APPS 443 (")
    error_message = "On-premises networks reach the listed apps, on 443 only."
  }
}
