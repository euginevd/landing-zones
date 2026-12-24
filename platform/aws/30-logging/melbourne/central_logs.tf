# Logs AWS only writes in their own region first, such as firewall logs, copied to the archive account here as they
# arrive (decision 0084). The rule covers every CloudWatch log group, in every account, in the regions with no archive.
resource "aws_observabilityadmin_centralization_rule_for_organization" "central" {
  for_each  = length(local.central_for) > 0 ? { central = local.central_for } : {}
  provider  = aws.management
  rule_name = "lz-central-logs-${local.region_code}"
  rule {
    source {
      regions = each.value
      scope   = "OrganizationId = '${local.org_id}'"
      source_logs_configuration {
        encrypted_log_group_strategy = "ALLOW"
        log_group_selection_criteria = "*"
      }
    }
    destination {
      account = local.log_archive
      region  = local.region
      destination_logs_configuration {
        logs_encryption_configuration {
          encryption_strategy                     = "CUSTOMER_MANAGED"
          encryption_scope                        = "NEW_DESTINATION_LOG_GROUPS"
          encryption_conflict_resolution_strategy = "ALLOW" # Never drop a log over its key.
          kms_key_arn                             = module.log_archive.kms_key_arn
        }
        log_group_name_configuration {
          log_group_name_pattern = "${module.log_archive.central_log_group_prefix}/$${source.accountId}/$${source.region}/$${source.logGroup}"
        }
      }
    }
  }
}
