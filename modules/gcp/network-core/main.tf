# Global network (docs/spec/gcp.md section 6, Cross-Cloud Network): VPCs, NCC hub, ranges, DNS, hierarchical firewall.

locals {
  envs = { prod = var.projects.prod, nonprod = var.projects.nonprod, dev = var.projects.dev }
  vpcs = merge({ hub = var.projects.network }, local.envs)
  org  = "organizations/${var.org_id}"

  # Each VPC's reserved range per region; hub uses the shared /15's hub and DNS ranges.
  reservations = merge([for r, v in var.regions : merge(
    { for e in keys(local.envs) : "${r}/${e}" => { region = r, vpc = e, cidr = v.ranges[e] } },
    { "${r}/hub" = { region = r, vpc = "hub", cidr = v.ranges.hub } },
  )]...)
  ranges_of = { for e in keys(local.envs) : e => [for r, v in var.regions : v.ranges[e]] }
  google_ranges = {
    iap          = ["35.235.240.0/20"]
    health_check = ["35.191.0.0/16", "130.211.0.0/22"]
  }
  psc_ip = { for i, k in keys(local.vpcs) : k => cidrhost(var.regions.sydney.ranges.psc, 10 + i) }
}

resource "google_compute_network" "this" {
  for_each                                  = local.vpcs
  project                                   = each.value
  name                                      = "vpc-${each.key}"
  auto_create_subnetworks                   = false
  routing_mode                              = "GLOBAL"
  delete_default_routes_on_create           = true
  network_firewall_policy_enforcement_order = "BEFORE_CLASSIC_FIREWALL"
}

# Egress to the internet leaves through Cloud NAT per region, inspected by the org firewall policy.
resource "google_compute_route" "internet" {
  for_each         = google_compute_network.this
  project          = each.value.project
  name             = "${each.value.name}-internet"
  network          = each.value.id
  dest_range       = "0.0.0.0/0"
  next_hop_gateway = "default-internet-gateway"
  priority         = 1000
}

resource "google_compute_shared_vpc_host_project" "this" {
  for_each = local.envs
  project  = each.value
}

# Network Connectivity Center: one hub, every VPC a spoke, routing across all regions as one policy.
resource "google_network_connectivity_hub" "this" {
  project         = var.projects.network
  name            = "ncc-lz"
  description     = "Group hub: Shared VPC spokes, hybrid links"
  preset_topology = "MESH"
  export_psc      = false
  labels          = var.labels
}

resource "google_network_connectivity_spoke" "vpc" {
  for_each = google_compute_network.this
  project  = var.projects.network
  name     = "spoke-${each.key}"
  location = "global"
  hub      = google_network_connectivity_hub.this.id
  linked_vpc_network {
    uri = each.value.self_link
  }
  labels = var.labels
}

# The IP plan's ranges reserved per VPC and region; vending allocates team subnets from them.
resource "google_network_connectivity_internal_range" "reserved" {
  for_each      = local.reservations
  project       = local.vpcs[each.value.vpc]
  name          = "ir-${each.value.vpc}-${each.value.region}"
  network       = google_compute_network.this[each.value.vpc].self_link
  ip_cidr_range = each.value.cidr
  usage         = "FOR_VPC"
  peering       = "FOR_SELF"
  description   = "Reserved from the IP plan for ${each.value.vpc} in ${each.value.region}"
  labels        = var.labels
}

# DNS: one private zone for gcp.reef.internal, forwarding to on-premises and the other clouds from the hub.
resource "google_dns_managed_zone" "internal" {
  project     = var.projects.network
  name        = "gcp-reef-internal"
  dns_name    = "${var.internal_zone}."
  visibility  = "private"
  description = "GCP's part of reef.internal"
  private_visibility_config {
    dynamic "networks" {
      for_each = google_compute_network.this
      content {
        network_url = networks.value.id
      }
    }
  }
  labels = var.labels
}

resource "google_dns_managed_zone" "forward" {
  for_each   = var.dns_forwarders
  project    = var.projects.network
  name       = "fwd-${replace(each.key, ".", "-")}"
  dns_name   = "${each.key}."
  visibility = "private"
  private_visibility_config {
    networks {
      network_url = google_compute_network.this["hub"].id
    }
  }
  forwarding_config {
    dynamic "target_name_servers" {
      for_each = each.value
      content {
        ipv4_address    = target_name_servers.value
        forwarding_path = "private"
      }
    }
  }
  labels = var.labels
}

resource "google_dns_managed_zone" "peer" {
  for_each   = { for p in setproduct(keys(local.envs), keys(var.dns_forwarders)) : "${p[0]}/${p[1]}" => { env = p[0], domain = p[1] } }
  project    = local.envs[each.value.env]
  name       = "peer-${replace(each.value.domain, ".", "-")}"
  dns_name   = "${each.value.domain}."
  visibility = "private"
  private_visibility_config {
    networks {
      network_url = google_compute_network.this[each.value.env].id
    }
  }
  peering_config {
    target_network {
      network_url = google_compute_network.this["hub"].id
    }
  }
  labels = var.labels
}

resource "google_dns_policy" "inbound" {
  project                   = var.projects.network
  name                      = "lz-inbound"
  enable_inbound_forwarding = true
  enable_logging            = true
  networks {
    network_url = google_compute_network.this["hub"].id
  }
}

resource "google_dns_policy" "logging" {
  for_each       = local.envs
  project        = each.value
  name           = "lz-logging"
  enable_logging = true
  networks {
    network_url = google_compute_network.this[each.key].id
  }
}

# Private Service Connect for Google APIs in every VPC, so API traffic stays private.
resource "google_compute_global_address" "psc" {
  for_each     = google_compute_network.this
  project      = each.value.project
  name         = "psc-googleapis"
  address_type = "INTERNAL"
  purpose      = "PRIVATE_SERVICE_CONNECT"
  network      = each.value.id
  address      = local.psc_ip[each.key]
}

resource "google_compute_global_forwarding_rule" "psc" {
  for_each              = google_compute_network.this
  project               = each.value.project
  name                  = "pscgoogleapis${each.key}"
  network               = each.value.id
  ip_address            = google_compute_global_address.psc[each.key].id
  target                = "all-apis"
  load_balancing_scheme = ""
}

resource "google_dns_managed_zone" "googleapis" {
  for_each   = google_compute_network.this
  project    = each.value.project
  name       = "googleapis"
  dns_name   = "googleapis.com."
  visibility = "private"
  private_visibility_config {
    networks {
      network_url = each.value.id
    }
  }
  labels = var.labels
}

resource "google_dns_record_set" "googleapis" {
  for_each     = { for p in setproduct(keys(local.vpcs), ["*.googleapis.com.", "googleapis.com."]) : "${p[0]}/${p[1]}" => { vpc = p[0], name = p[1] } }
  project      = local.vpcs[each.value.vpc]
  managed_zone = google_dns_managed_zone.googleapis[each.value.vpc].name
  name         = each.value.name
  type         = each.value.name == "googleapis.com." ? "A" : "CNAME"
  ttl          = 300
  rrdatas      = each.value.name == "googleapis.com." ? [local.psc_ip[each.value.vpc]] : ["googleapis.com."]
}
