# Sensitive data discovery: every bucket and BigQuery table in the group is profiled for customer data, one scan per Australian region.

locals {
  discovery_regions = { for k, r in module.config.regions : k => r.location if contains(["sydney", "melbourne"], k) }
  # What customer data in Australia looks like; the class on the label says whether it belongs there.
  customer_info_types = ["AUSTRALIA_TAX_FILE_NUMBER", "AUSTRALIA_MEDICARE_NUMBER", "AUSTRALIA_PASSPORT", "AUSTRALIA_DRIVERS_LICENSE_NUMBER", "CREDIT_CARD_NUMBER", "EMAIL_ADDRESS"]
}

resource "google_data_loss_prevention_inspect_template" "customer_data" {
  for_each     = local.discovery_regions
  parent       = "projects/${local.keys}/locations/${each.value}"
  display_name = "lz-customer-data"
  inspect_config {
    min_likelihood = "LIKELY"
    dynamic "info_types" {
      for_each = local.customer_info_types
      content {
        name = info_types.value
      }
    }
  }
}

# The service agent reads data to profile it; nobody else gains access.
resource "google_organization_iam_member" "discovery" {
  org_id = module.config.org_id
  role   = "roles/dlp.orgdriver"
  member = "serviceAccount:service-${local.projects.security_tooling.number}@dlp-api.iam.gserviceaccount.com"
}

resource "google_data_loss_prevention_discovery_config" "group" {
  for_each          = local.discovery_regions
  parent            = "organizations/${module.config.org_id}/locations/${each.value}"
  location          = each.value
  display_name      = "lz-discovery-${each.key}"
  status            = "RUNNING"
  inspect_templates = [google_data_loss_prevention_inspect_template.customer_data[each.key].id]

  org_config {
    project_id = local.keys
    location {
      organization_id = module.config.org_id
    }
  }
  targets {
    cloud_storage_target {
      filter {
        others {}
      }
    }
  }
  targets {
    big_query_target {
      filter {
        other_tables {}
      }
    }
  }
  # Results go to Security Command Center, which already feeds Sentinel.
  actions {
    publish_to_scc {}
  }
  depends_on = [google_organization_iam_member.discovery]
}

output "discovery" {
  description = "Where sensitive data discovery runs, and what it looks for."
  value       = { regions = { for k, d in google_data_loss_prevention_discovery_config.group : k => d.location }, info_types = local.customer_info_types }
}
