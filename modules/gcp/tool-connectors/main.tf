# Tool connectors (docs/spec/tooling.md): each vendor's service account, with narrow roles at the organisation. No keys here.

locals {
  grants = merge([for k, c in var.connectors : { for r in c.roles : "${k}/${r}" => { tool = k, role = r, member = c.member } }]...)
}

resource "google_organization_iam_member" "tool" {
  for_each = local.grants
  org_id   = var.org_id
  role     = each.value.role
  member   = each.value.member
}

# EDR and vulnerability agents on every server, from Artifactory only.
resource "google_os_config_v2_policy_orchestrator_for_organization" "agents" {
  count                  = length(var.server_agents) > 0 ? 1 : 0
  organization_id        = var.org_id
  policy_orchestrator_id = "lz-security-agents"
  action                 = "UPSERT"
  state                  = "ACTIVE"
  description            = "EDR and vulnerability agents on every server"
  orchestrated_resource {
    id = "lz-security-agents"
    os_policy_assignment_v1_payload {
      instance_filter {
        all = true
      }
      os_policies {
        id   = "security-agents"
        mode = "ENFORCEMENT"
        resource_groups {
          inventory_filters {
            os_short_name = "debian"
          }
          inventory_filters {
            os_short_name = "ubuntu"
          }
          resources {
            id = "repo-apt"
            repository {
              apt {
                archive_type = "DEB"
                uri          = var.artifactory.apt
                distribution = "stable"
                components   = ["main"]
              }
            }
          }
          dynamic "resources" {
            for_each = var.server_agents
            content {
              id = "${resources.key}-deb"
              pkg {
                desired_state = "INSTALLED"
                apt {
                  name = resources.value.linux
                }
              }
            }
          }
        }
        resource_groups {
          inventory_filters {
            os_short_name = "rhel"
          }
          resources {
            id = "repo-yum"
            repository {
              yum {
                id       = "lz-agents"
                base_url = var.artifactory.yum
              }
            }
          }
          dynamic "resources" {
            for_each = var.server_agents
            content {
              id = "${resources.key}-rpm"
              pkg {
                desired_state = "INSTALLED"
                yum {
                  name = resources.value.linux
                }
              }
            }
          }
        }
        resource_groups {
          inventory_filters {
            os_short_name = "windows"
          }
          resources {
            id = "repo-goo"
            repository {
              goo {
                name = "lz-agents"
                url  = var.artifactory.goo
              }
            }
          }
          dynamic "resources" {
            for_each = var.server_agents
            content {
              id = "${resources.key}-goo"
              pkg {
                desired_state = "INSTALLED"
                googet {
                  name = resources.value.windows
                }
              }
            }
          }
        }
      }
      rollout {
        min_wait_duration = "600s"
        disruption_budget {
          percent = 10
        }
      }
    }
  }
  orchestration_scope {
    selectors {
      resource_hierarchy_selector {
        included_folders = var.agent_folders
      }
    }
  }
}
