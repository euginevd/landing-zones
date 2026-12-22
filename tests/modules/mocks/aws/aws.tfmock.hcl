# Shared mock data for the AWS provider. Fictional IDs only.
mock_data "aws_caller_identity" {
  defaults = {
    account_id = "111111111111"
    arn        = "arn:aws:iam::111111111111:role/lz-deploy"
    user_id    = "AROAEXAMPLE:pipeline"
  }
}

mock_data "aws_region" {
  defaults = {
    name   = "ap-southeast-2"
    region = "ap-southeast-2"
  }
}

mock_data "aws_partition" {
  defaults = {
    partition  = "aws"
    dns_suffix = "amazonaws.com"
  }
}

mock_data "aws_organizations_organization" {
  defaults = {
    id                = "o-reef000001"
    arn               = "arn:aws:organizations::111111111111:organization/o-reef000001"
    master_account_id = "111111111111"
    roots = [{
      id           = "r-abcd"
      arn          = "arn:aws:organizations::111111111111:root/o-reef000001/r-abcd"
      name         = "Root"
      policy_types = []
    }]
  }
}

mock_data "aws_ssoadmin_instances" {
  defaults = {
    arns               = ["arn:aws:sso:::instance/ssoins-reef000000000001"]
    identity_store_ids = ["d-9767000001"]
  }
}

mock_data "aws_availability_zones" {
  defaults = {
    names    = ["ap-southeast-2a", "ap-southeast-2b", "ap-southeast-2c"]
    zone_ids = ["apse2-az1", "apse2-az2", "apse2-az3"]
  }
}

mock_resource "aws_iam_role" {
  defaults = {
    arn = "arn:aws:iam::111111111111:role/mock"
  }
}

mock_resource "aws_iam_openid_connect_provider" {
  defaults = {
    arn = "arn:aws:iam::111111111111:oidc-provider/token.actions.githubusercontent.com"
  }
}

mock_resource "aws_kms_key" {
  defaults = {
    arn    = "arn:aws:kms:ap-southeast-2:111111111111:key/mrk-00000000000000000000000000000001"
    key_id = "mrk-00000000000000000000000000000001"
  }
}

mock_resource "aws_s3_bucket" {
  defaults = {
    arn    = "arn:aws:s3:::mock-bucket"
    region = "ap-southeast-2"
  }
}

mock_resource "aws_organizations_organization" {
  defaults = {
    id                = "o-reef000001"
    arn               = "arn:aws:organizations::111111111111:organization/o-reef000001"
    master_account_id = "111111111111"
    roots = [{
      id           = "r-abcd"
      arn          = "arn:aws:organizations::111111111111:root/o-reef000001/r-abcd"
      name         = "Root"
      policy_types = []
    }]
  }
}

mock_resource "aws_organizations_organizational_unit" {
  defaults = {
    id  = "ou-abcd-mock0001"
    arn = "arn:aws:organizations::111111111111:ou/o-reef000001/ou-abcd-mock0001"
  }
}

mock_resource "aws_organizations_account" {
  defaults = {
    id  = "222222222222"
    arn = "arn:aws:organizations::111111111111:account/o-reef000001/222222222222"
  }
}

mock_resource "aws_organizations_policy" {
  defaults = {
    arn = "arn:aws:organizations::111111111111:policy/o-reef000001/service_control_policy/p-mock0001"
  }
}

mock_resource "aws_ssoadmin_permission_set" {
  defaults = {
    arn = "arn:aws:sso:::permissionSet/ssoins-reef000000000001/ps-mock000000000001"
  }
}

mock_resource "aws_sns_topic" {
  defaults = {
    arn = "arn:aws:sns:ap-southeast-2:111111111111:mock"
  }
}

mock_resource "aws_cloudwatch_log_group" {
  defaults = {
    arn = "arn:aws:logs:ap-southeast-2:111111111111:log-group:mock"
  }
}

mock_resource "aws_vpc" {
  defaults = {
    arn        = "arn:aws:ec2:ap-southeast-2:111111111111:vpc/vpc-0mock"
    cidr_block = "10.66.0.0/22"
  }
}

mock_resource "aws_subnet" {
  defaults = {
    arn = "arn:aws:ec2:ap-southeast-2:111111111111:subnet/subnet-0mock"
  }
}

mock_resource "aws_backup_vault" {
  defaults = {
    arn = "arn:aws:backup:ap-southeast-2:111111111111:backup-vault:mock"
  }
}

mock_resource "aws_networkmanager_global_network" {
  defaults = {
    arn = "arn:aws:networkmanager::111111111111:global-network/global-network-0mock"
  }
}

mock_resource "aws_networkmanager_core_network" {
  defaults = {
    arn = "arn:aws:networkmanager::111111111111:core-network/core-network-0mock"
  }
}

mock_resource "aws_vpc_ipam_pool" {
  defaults = {
    arn = "arn:aws:ec2::111111111111:ipam-pool/ipam-pool-0mock"
  }
}

mock_resource "aws_wafv2_web_acl" {
  defaults = {
    arn = "arn:aws:wafv2:us-east-1:111111111111:global/webacl/mock/00000000-0000-0000-0000-000000000000"
  }
}

mock_resource "aws_networkfirewall_firewall_policy" {
  defaults = {
    arn = "arn:aws:network-firewall:ap-southeast-2:111111111111:firewall-policy/mock"
  }
}

mock_resource "aws_route53_resolver_firewall_rule_group" {
  defaults = {
    arn = "arn:aws:route53resolver:ap-southeast-2:111111111111:firewall-rule-group/rslvr-frg-mock"
  }
}

mock_resource "aws_lb" {
  defaults = {
    arn = "arn:aws:elasticloadbalancing:ap-southeast-2:111111111111:loadbalancer/app/mock/0000000000000000"
  }
}

mock_resource "aws_acmpca_certificate_authority" {
  defaults = {
    arn = "arn:aws:acm-pca:ap-southeast-2:111111111111:certificate-authority/00000000-0000-0000-0000-000000000000"
  }
}

mock_resource "aws_bedrock_guardrail" {
  defaults = {
    guardrail_arn = "arn:aws:bedrock:ap-southeast-2:111111111111:guardrail/mock"
    guardrail_id  = "mockguardrail"
  }
}

mock_data "aws_identitystore_group" {
  defaults = {
    group_id     = "9067000001-00000000-0000-0000-0000-000000000001"
    display_name = "cld-mock"
  }
}

mock_resource "aws_securityhub_configuration_policy" {
  defaults = {
    id  = "00000000-0000-0000-0000-00000000c0f1"
    arn = "arn:aws:securityhub:ap-southeast-2:111111111111:configuration-policy/00000000-0000-0000-0000-00000000c0f1"
  }
}

mock_resource "aws_detective_graph" {
  defaults = {
    graph_arn = "arn:aws:detective:ap-southeast-2:111111111111:graph:0000000000000000"
  }
}

mock_resource "aws_guardduty_detector" {
  defaults = {
    id = "00000000000000000000000000000001"
  }
}

mock_resource "aws_kms_replica_key" {
  defaults = {
    arn = "arn:aws:kms:ap-southeast-4:111111111111:key/mrk-00000000000000000000000000000001"
  }
}

mock_data "aws_kms_alias" {
  defaults = {
    arn            = "arn:aws:kms:ap-southeast-4:300000000001:alias/mock"
    target_key_arn = "arn:aws:kms:ap-southeast-4:300000000001:key/mrk-00000000000000000000000000000001"
    target_key_id  = "mrk-00000000000000000000000000000001"
  }
}

mock_resource "aws_ce_anomaly_monitor" {
  defaults = {
    arn = "arn:aws:ce::111111111111:anomalymonitor/00000000-0000-0000-0000-000000000001"
  }
}

mock_resource "aws_ram_resource_share" {
  defaults = {
    arn = "arn:aws:ram:ap-southeast-2:200000000011:resource-share/00000000-0000-0000-0000-000000000001"
  }
}

mock_resource "aws_bedrockagentcore_policy_engine" {
  defaults = {
    policy_engine_arn = "arn:aws:bedrock-agentcore:ap-southeast-2:111111111111:policy-engine/mock_syd_tools_policy-abcde12345"
    policy_engine_id  = "mock_syd_tools_policy-abcde12345"
  }
}

mock_resource "aws_resiliencehubv2_policy" {
  defaults = {
    arn = "arn:aws:resiliencehub:ap-southeast-2:111111111111:policy/mock"
  }
}

mock_resource "aws_resiliencehubv2_service" {
  defaults = {
    arn = "arn:aws:resiliencehub:ap-southeast-2:111111111111:service/mock"
  }
}
