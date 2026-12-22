mock_provider "azurerm" {
  source = "../../../tests/modules/mocks/azurerm"
}
mock_provider "azurerm" {
  alias  = "security"
  source = "../../../tests/modules/mocks/azurerm"
}

override_data {
  target = data.terraform_remote_state.identity
  values = {
    outputs = { break_glass_object_ids = ["00000000-0000-0000-0000-000000000021", "00000000-0000-0000-0000-000000000022"] }
  }
}

# The Sentinel workspace gets its own ID, so anything pointed at the operations workspace instead fails.
override_resource {
  target = azurerm_log_analytics_workspace.sentinel
  values = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000102/resourceGroups/rg-lz-sentinel-syd/providers/Microsoft.OperationalInsights/workspaces/law-lz-sentinel-syd"
    workspace_id = "00000000-0000-0000-0000-0000000000c2"
  }
}

run "logging" {
  command = apply

  assert {
    condition     = !output.protection.ops_local_auth && !output.protection.sentinel_local_auth
    error_message = "Workspaces take Entra-authenticated ingestion only."
  }
  assert {
    condition     = output.protection.archive_immutable == "Locked" && output.protection.archive_days >= 2557
    error_message = "The archive must be locked immutable for seven years."
  }
  assert {
    condition     = alltrue([for l in output.protection.locks : l == "CanNotDelete"])
    error_message = "Log stores can't be deleted (GR-06)."
  }
  assert {
    condition     = contains(output.protection.entra_categories, "SignInLogs") && contains(output.protection.entra_categories, "AuditLogs")
    error_message = "Entra sign-in and audit logs must reach Sentinel and the archive."
  }
  assert {
    condition     = length(output.protection.activity_targets) == 8
    error_message = "Every platform subscription sends activity logs."
  }
  assert {
    condition     = alltrue([for w in output.protection.activity_workspace : w == output.sentinel_workspace_id]) && length(output.protection.activity_workspace) == 1 && contains(output.protection.archive_export, "AzureActivity")
    error_message = "Activity logs go to Sentinel, and Sentinel exports them to the seven-year archive."
  }
  assert {
    condition     = output.protection.detections["lz-break-glass-sign-in"].query == "SigninLogs\n| where UserId in (\"00000000-0000-0000-0000-000000000021\", \"00000000-0000-0000-0000-000000000022\")\n| project TimeGenerated, UserPrincipalName, IPAddress, Location, ResultType, AppDisplayName\n"
    error_message = "The break-glass alert must watch both accounts, with the same query it had before it moved to detections/."
  }
  assert {
    condition = (
      output.protection.detections["lz-break-glass-sign-in"].severity == "High"
      && output.protection.detections["lz-break-glass-sign-in"].display_name == "Break-glass account sign-in"
      && output.protection.detections["lz-break-glass-sign-in"].query_frequency == "PT5M"
      && output.protection.detections["lz-break-glass-sign-in"].query_period == "PT5M"
      && output.protection.detections["lz-break-glass-sign-in"].trigger_operator == "GreaterThan"
      && output.protection.detections["lz-break-glass-sign-in"].tactics == toset(["InitialAccess", "PrivilegeEscalation"])
      && output.protection.detections["lz-break-glass-sign-in"].techniques == toset(["T1078"])
    )
    error_message = "The break-glass alert keeps its severity, five-minute schedule and MITRE mapping."
  }
  assert {
    condition     = jsonencode(keys(output.protection.detections)) == jsonencode(sort([for f in fileset("../../../detections", "*.yaml") : trimsuffix(f, ".yaml") if !endswith(f, ".samples.yaml")]))
    error_message = "Every rule file in detections/ becomes one Sentinel rule, named after the file, and nothing else does."
  }
  assert {
    condition     = output.protection.detections["lz-log-source-silent"].query_frequency == "PT1H" && output.protection.detections["lz-log-source-silent"].query_period == "P7D"
    error_message = "Rule durations convert from 1h and 7d to ISO 8601."
  }
  assert {
    condition     = jsonencode(sort(output.protection.sentinel_health)) == jsonencode(["Analytics", "Automation", "DataConnectors"])
    error_message = "Sentinel health covers analytics rules, automation and data connectors."
  }
}

run "defender_xdr_and_aws_reach_sentinel" {
  command = apply
  variables {
    aws_feeds = {
      syd = {
        role_arn = "arn:aws:iam::200000000001:role/OIDC_lz-sentinel-syd"
        sqs_urls = {
          vpc_flow  = "https://sqs.ap-southeast-2.amazonaws.com/200000000001/lz-sentinel-syd-vpc-flow"
          guardduty = "https://sqs.ap-southeast-2.amazonaws.com/200000000001/lz-sentinel-syd-guardduty"
        }
      }
      mel = {
        role_arn = "arn:aws:iam::200000000001:role/OIDC_lz-sentinel-mel"
        sqs_urls = { guardduty = "https://sqs.ap-southeast-4.amazonaws.com/200000000001/lz-sentinel-mel-guardduty" }
      }
    }
  }
  assert {
    condition     = output.protection.defender_xdr == output.sentinel_workspace_id
    error_message = "Defender XDR incidents and alerts must reach the Sentinel workspace."
  }
  assert {
    condition = jsonencode(output.protection.aws_connectors) == jsonencode({
      "syd-vpc-flow"  = { table = "AWSVPCFlow", sqs_urls = ["https://sqs.ap-southeast-2.amazonaws.com/200000000001/lz-sentinel-syd-vpc-flow"], role_arn = "arn:aws:iam::200000000001:role/OIDC_lz-sentinel-syd", workspace = output.sentinel_workspace_id }
      "syd-guardduty" = { table = "AWSGuardDuty", sqs_urls = ["https://sqs.ap-southeast-2.amazonaws.com/200000000001/lz-sentinel-syd-guardduty"], role_arn = "arn:aws:iam::200000000001:role/OIDC_lz-sentinel-syd", workspace = output.sentinel_workspace_id }
      "mel-guardduty" = { table = "AWSGuardDuty", sqs_urls = ["https://sqs.ap-southeast-4.amazonaws.com/200000000001/lz-sentinel-mel-guardduty"], role_arn = "arn:aws:iam::200000000001:role/OIDC_lz-sentinel-mel", workspace = output.sentinel_workspace_id }
    })
    error_message = "One AWS S3 connector per region and log type, each into its own table with its own queue and role."
  }
}

run "no_aws_connectors_without_feeds" {
  command = plan
  assert {
    condition     = length(azurerm_sentinel_data_connector_aws_s3.aws) == 0
    error_message = "AWS connectors wait for the AWS feeds."
  }
}

run "aws_role_must_start_with_oidc" {
  command = plan
  variables {
    aws_feeds = { syd = { role_arn = "arn:aws:iam::200000000001:role/lz-sentinel-syd", sqs_urls = { guardduty = "https://sqs.ap-southeast-2.amazonaws.com/200000000001/q" } } }
  }
  expect_failures = [var.aws_feeds]
}
