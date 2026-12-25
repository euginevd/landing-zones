mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  name                = "amla-dev-syd-vpc"
  region              = "ap-southeast-2"
  segment             = "nonprod"
  ipam_pool_id        = "ipam-pool-0mocknonprod"
  core_network_id     = "core-network-0mock0000000000001"
  core_network_arn    = "arn:aws:networkmanager::200000000011:core-network/core-network-0mock0000000000001"
  route_cidrs         = ["10.64.0.0/11"]
  dns_profile_id      = "rp-mocksydney"
  flow_log_bucket_arn = "arn:aws:s3:::lz-log-archive-syd-200000000001"
  tags                = { app = "amla", environment = "dev" }
}

run "private_vpc" {
  command = apply

  assert {
    condition     = aws_vpc.this.ipv4_ipam_pool_id == "ipam-pool-0mocknonprod" && aws_vpc.this.ipv4_netmask_length == 22
    error_message = "The range must come from the IPAM pool."
  }
  assert {
    condition     = aws_vpc.this.tags.segment == "nonprod" && aws_networkmanager_vpc_attachment.this[0].tags.segment == "nonprod"
    error_message = "The segment tag satisfies the IPAM pool and picks the Cloud WAN segment."
  }
  assert {
    condition     = join(",", aws_subnet.private[*].availability_zone) == "ap-southeast-2a,ap-southeast-2b"
    error_message = "Two availability zones by default."
  }
  assert {
    condition     = join(",", aws_subnet.private[*].cidr_block) == "10.66.0.0/24,10.66.1.0/24"
    error_message = "Subnets are carved from the VPC's own range."
  }
  assert {
    condition     = join(",", sort([for e in aws_vpc_endpoint.gateway : e.service_name])) == "com.amazonaws.ap-southeast-2.dynamodb,com.amazonaws.ap-southeast-2.s3"
    error_message = "S3 and DynamoDB get gateway endpoints."
  }
  assert {
    condition     = keys(aws_route.core)[0] == "10.64.0.0/11" && length(aws_route.core) == 1
    error_message = "Only the ranges given are routed."
  }
  assert {
    condition     = aws_route53profiles_association.this[0].profile_id == "rp-mocksydney"
    error_message = "The VPC must use the shared DNS profile, or the interface endpoints won't resolve."
  }
  assert {
    condition     = aws_flow_log.this.traffic_type == "ALL" && aws_flow_log.this.log_destination == "arn:aws:s3:::lz-log-archive-syd-200000000001"
    error_message = "Flow logs go to Log Archive."
  }
}

run "critical_uses_three_zones" {
  command = plan
  variables {
    az_count = 3
  }
  assert {
    condition     = length(aws_subnet.private) == 3
    error_message = "Critical workloads span three availability zones."
  }
}

run "no_default_route" {
  command = plan
  variables {
    route_cidrs = ["0.0.0.0/0"]
  }
  expect_failures = [var.route_cidrs]
}

run "no_other_segment" {
  command = plan
  variables {
    segment = "shared"
  }
  expect_failures = [var.segment]
}

run "size_within_the_pool" {
  command = plan
  variables {
    netmask_length = 16
  }
  expect_failures = [var.netmask_length]
}

run "whole_netmask_only" {
  command = plan
  variables {
    netmask_length = 22.5
  }
  expect_failures = [var.netmask_length]
}

run "no_default_route_in_another_form" {
  command = plan
  variables {
    route_cidrs = ["10.64.0.0/11", "0.0.0.0/00"]
  }
  expect_failures = [var.route_cidrs]
}

run "no_ipv6_default_route" {
  command = plan
  variables {
    route_cidrs = ["::/0"]
  }
  expect_failures = [var.route_cidrs]
}

run "only_private_ranges" {
  command = plan
  variables {
    route_cidrs = ["8.8.8.0/24"]
  }
  expect_failures = [var.route_cidrs]
}

run "only_valid_cidrs" {
  command = plan
  variables {
    route_cidrs = ["10.64.0.0/11", "10.64.0.0/33"]
  }
  expect_failures = [var.route_cidrs]
}

run "detached" {
  command = plan
  variables {
    attached = false
  }
  assert {
    condition     = length(aws_networkmanager_vpc_attachment.this) == 0 && length(aws_route.core) == 0 && length(aws_route53profiles_association.this) == 0
    error_message = "A detached VPC has no Cloud WAN attachment, core routes or hub DNS."
  }
}

run "approved_egress_goes_to_the_hub" {
  command = plan
  variables {
    approved_egress = true
  }
  assert {
    condition     = aws_route.approved_egress[0].destination_cidr_block == "0.0.0.0/0" && aws_route.approved_egress[0].core_network_arn == var.core_network_arn
    error_message = "An approved route out goes over the core network to the hub firewall."
  }
}
