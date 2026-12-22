module "ip_plan" {
  source = "../../shared/ip-plan"
}

locals {
  # Fictional organisation, billing account and project IDs. Replace when adopting (docs/guides/production.md).
  org_id          = "100000000001"
  customer_id     = "C00reef01"
  domain          = "reef.example.com"
  billing_account = "0A0A0A-0B0B0B-0C0C0C"
  prefix          = "reef"

  # Platform projects by folder (docs/spec/gcp.md section 2). Project IDs carry the group prefix.
  projects = {
    seed             = { name = "sec-tf-seed", folder = "bootstrap" }
    log_archive      = { name = "sec-log-archive", folder = "common" }
    security_tooling = { name = "sec-security-tooling", folder = "common" }
    forensics        = { name = "sec-forensics", folder = "common" }
    recovery         = { name = "sec-recovery", folder = "common" }
    identity         = { name = "infra-identity", folder = "common" }
    ai_platform      = { name = "infra-ai-platform", folder = "common" }
    shared_services  = { name = "infra-shared-services", folder = "common" }
    network          = { name = "infra-network", folder = "network" }
    vpc_prod         = { name = "infra-vpc-prod", folder = "network" }
    vpc_nonprod      = { name = "infra-vpc-nonprod", folder = "network" }
    vpc_dev          = { name = "infra-vpc-dev", folder = "network" }
  }
  project_ids = { for k, p in local.projects : k => "${local.prefix}-${p.name}" }

  regions = {
    sydney    = { location = "australia-southeast1", code = "syd", pair = "australia-southeast2" }
    melbourne = { location = "australia-southeast2", code = "mel", pair = "australia-southeast1" }
    singapore = { location = "asia-southeast1", code = "sin", pair = "asia-southeast2" }
  }

  # Folders by key; display names as in the spec. Environment folders hold team projects.
  folders = {
    bootstrap      = "Bootstrap"
    common         = "Common"
    network        = "Network"
    production     = "Production"
    nonproduction  = "Nonproduction"
    development    = "Development"
    sandbox        = "Sandbox"
    policy_staging = "Policy Staging"
    transitional   = "Transitional"
    decommissioned = "Decommissioned"
  }

  # Environment => folder and Shared VPC host. test lives in Nonproduction.
  environments = {
    prod = { folder = "production", host = "vpc_prod" }
    test = { folder = "nonproduction", host = "vpc_nonprod" }
    dev  = { folder = "development", host = "vpc_dev" }
    sbx  = { folder = "sandbox", host = null }
  }

  # Per region: hub (shared /15) and a range per Shared VPC. Nonprod's /15 splits into nonprod and dev.
  networks = { for r, v in module.ip_plan.plan.gcp : r => {
    hub     = cidrsubnet(v.environments.shared, 9, 0)
    dns     = cidrsubnet(v.environments.shared, 9, 1)
    psc     = cidrsubnet(v.environments.shared, 9, 2)
    ad      = cidrsubnet(v.environments.shared, 9, 3)
    ai      = cidrsubnet(v.environments.shared, 7, 1)
    prod    = v.environments.prod
    nonprod = cidrsubnet(v.environments.nonprod, 1, 0)
    dev     = cidrsubnet(v.environments.nonprod, 1, 1)
    sandbox = v.environments.sandbox
  } }

  state = {
    bucket = "${local.prefix}-lz-tfstate-syd"
    prefix = "platform/gcp"
  }

  # Inbound DNS forwarder addresses in the hub VPC, which AWS and Azure forward gcp.reef.internal to.
  dns_inbound = { for r in ["sydney", "melbourne"] : r => cidrhost(local.networks[r].hub, 2) }
}
