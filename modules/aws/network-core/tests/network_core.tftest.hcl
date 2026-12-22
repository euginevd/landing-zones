mock_provider "aws" {
  source = "../../../tests/modules/mocks/aws"
}

variables {
  network_account_id = "200000000011"
  aws_block          = "10.64.0.0/11"
  ip_plan = {
    sydney    = { block = "10.64.0.0/13", environments = { prod = "10.64.0.0/15", nonprod = "10.66.0.0/15", shared = "10.68.0.0/15", sandbox = "10.70.0.0/15" } }
    melbourne = { block = "10.72.0.0/13", environments = { prod = "10.72.0.0/15", nonprod = "10.74.0.0/15", shared = "10.76.0.0/15", sandbox = "10.78.0.0/15" } }
    singapore = { block = "10.80.0.0/13", environments = { prod = "10.80.0.0/15", nonprod = "10.82.0.0/15", shared = "10.84.0.0/15", sandbox = "10.86.0.0/15" } }
  }
  environment_ou_arns = {
    prod    = "arn:aws:organizations::111111111111:ou/o-bank000001/ou-abcd-prod0001"
    nonprod = "arn:aws:organizations::111111111111:ou/o-bank000001/ou-abcd-nonp0001"
    shared  = "arn:aws:organizations::111111111111:ou/o-bank000001/ou-abcd-infr0001"
    sandbox = "arn:aws:organizations::111111111111:ou/o-bank000001/ou-abcd-sand0001"
  }
}

run "core_network_spans_three_regions" {
  command = plan

  assert {
    condition     = toset([for e in output.core_network_policy["core-network-configuration"]["edge-locations"] : e.location]) == toset(["ap-southeast-2", "ap-southeast-4", "ap-southeast-1"])
    error_message = "The core network must have an edge in Sydney, Melbourne and Singapore."
  }
  assert {
    condition     = length(aws_vpc_ipam.this.operating_regions) == 3
    error_message = "IPAM must operate in all three regions."
  }
  assert {
    condition     = length(aws_vpc_ipam_pool.env) == 12
    error_message = "There must be a pool per region and environment (3 x 4)."
  }
}

run "segments_stay_isolated" {
  command = plan

  # No share actions at all: segments only meet through inspection.
  assert {
    condition     = length([for a in output.core_network_policy["segment-actions"] : a if a.action == "share"]) == 0
    error_message = "Segments must not be shared directly with each other."
  }
  # prod and nonprod never route to each other, even through inspection.
  assert {
    condition = alltrue([
      for a in output.core_network_policy["segment-actions"] :
      !(a.segment == "prod" && contains(try(a["when-sent-to"].segments, []), "nonprod")) &&
      !(a.segment == "nonprod" && contains(try(a["when-sent-to"].segments, []), "prod"))
    ])
    error_message = "prod and nonprod must stay isolated."
  }
  # Every cross-segment path goes via the inspection function group.
  assert {
    condition = alltrue([
      for a in output.core_network_policy["segment-actions"] :
      a.via["network-function-groups"] == ["inspection"]
    ])
    error_message = "Cross-segment traffic must go through inspection."
  }
  assert {
    condition     = toset([for s in output.core_network_policy.segments : s.name]) == toset(["prod", "nonprod", "shared", "hybrid"])
    error_message = "Segments must be prod, nonprod, shared and hybrid."
  }
}

# tcla (travel) can't reach amla (bank) without passing inspection: both sit in prod, so it's prod to prod.
run "accounts_in_a_segment_meet_only_through_inspection" {
  command = plan

  assert {
    condition = alltrue([
      for s in output.core_network_policy.segments : s["isolate-attachments"] if contains(["prod", "nonprod"], s.name)
    ])
    error_message = "Team attachments must have no direct route to each other."
  }
  assert {
    condition = alltrue([
      for s in ["prod", "nonprod"] : length([
        for a in output.core_network_policy["segment-actions"] : a
        if a.action == "send-via" && a.segment == s && contains(a["when-sent-to"].segments, s) && a.via["network-function-groups"] == ["inspection"]
      ]) == 1
    ])
    error_message = "Traffic between accounts in one segment must go through inspection."
  }
}

run "pools_shared_to_matching_ou" {
  command = plan

  assert {
    condition     = aws_ram_principal_association.pools["prod"].principal == "arn:aws:organizations::111111111111:ou/o-bank000001/ou-abcd-prod0001"
    error_message = "Prod pools must be shared only with the prod OU."
  }
  assert {
    condition     = aws_vpc_ipam_pool_cidr.env["melbourne-nonprod"].cidr == "10.74.0.0/15"
    error_message = "Pool CIDRs must come from the IP plan."
  }
  assert {
    condition     = aws_networkmanager_dx_gateway_attachment.this.tags.segment == "hybrid"
    error_message = "Direct Connect must land in the hybrid segment."
  }
}

# Team accounts in the workload OUs can take a range and attach a VPC; Sandbox and everyone else can't attach.
run "team_accounts_can_attach" {
  command = plan

  assert {
    condition     = join(",", sort(keys(aws_ram_principal_association.core_network))) == "nonprod,prod"
    error_message = "The core network is shared only with the workload OUs."
  }
  assert {
    condition     = aws_ram_resource_share.core_network.region == "us-east-1" && !aws_ram_resource_share.core_network.allow_external_principals
    error_message = "AWS only shares a core network from us-east-1, and it must stay inside the organisation."
  }
  assert {
    condition     = aws_vpc_ipam_pool.env["sydney-nonprod"].allocation_resource_tags.segment == "nonprod"
    error_message = "Pools match on the segment tag, because dev and test share the nonprod pool."
  }
}
