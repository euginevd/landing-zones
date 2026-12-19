# AWS Managed Microsoft AD in infra-identity, only for servers that must join a domain, with a
# trust to the on-premises AD. Phase two: switched off until layer 50 provides the VPC.
resource "aws_directory_service_directory" "this" {
  provider    = aws.identity
  count       = var.enable_managed_ad ? 1 : 0
  name        = var.managed_ad.domain_name
  password    = var.managed_ad.admin_password
  type        = "MicrosoftAD"
  edition     = "Enterprise"
  enable_sso  = false
  description = "Domain services for domain-joined servers"
  vpc_settings {
    vpc_id     = var.managed_ad.vpc_id
    subnet_ids = var.managed_ad.subnet_ids
  }
}

resource "aws_directory_service_region" "melbourne" {
  provider     = aws.identity
  count        = var.enable_managed_ad ? 1 : 0
  directory_id = aws_directory_service_directory.this[0].id
  region_name  = var.replica_region
  vpc_settings {
    vpc_id     = var.managed_ad.vpc_id
    subnet_ids = var.managed_ad.subnet_ids
  }
}

resource "aws_directory_service_trust" "onprem" {
  provider                       = aws.identity
  count                          = var.enable_managed_ad ? 1 : 0
  directory_id                   = aws_directory_service_directory.this[0].id
  remote_domain_name             = var.managed_ad.onprem_domain
  trust_direction                = var.managed_ad.trust_direction
  trust_password                 = var.managed_ad.trust_password
  conditional_forwarder_ip_addrs = var.managed_ad.onprem_dns_ips
}
