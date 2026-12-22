# Sentinel workspace in sec-security-tooling, for the SOC.
resource "azurerm_resource_group" "sentinel" {
  provider = azurerm.security
  name     = "rg-lz-sentinel-syd"
  location = local.location
  tags     = local.tags
}

resource "azurerm_log_analytics_workspace" "sentinel" {
  provider                        = azurerm.security
  name                            = "law-lz-sentinel-syd"
  resource_group_name             = azurerm_resource_group.sentinel.name
  location                        = local.location
  sku                             = "PerGB2018"
  retention_in_days               = var.security_retention_days
  local_authentication_enabled    = false
  allow_resource_only_permissions = false
  tags                            = local.tags
}

resource "azurerm_sentinel_log_analytics_workspace_onboarding" "this" {
  provider     = azurerm.security
  workspace_id = azurerm_log_analytics_workspace.sentinel.id
}

resource "azurerm_management_lock" "sentinel" {
  provider   = azurerm.security
  name       = "lock-law-sentinel"
  scope      = azurerm_log_analytics_workspace.sentinel.id
  lock_level = "CanNotDelete"
  notes      = "Security logs (GR-06)."
}

# Sentinel health events (SentinelHealth table) for analytics rules, automation and data connectors.
resource "azurerm_monitor_diagnostic_setting" "sentinel_health" {
  provider                   = azurerm.security
  name                       = "lz-sentinel-health"
  target_resource_id         = "${azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id}/providers/Microsoft.SecurityInsights/settings/SentinelHealth"
  log_analytics_workspace_id = azurerm_log_analytics_workspace.sentinel.id

  dynamic "enabled_log" {
    for_each = toset(["Analytics", "Automation", "DataConnectors"])
    content {
      category = enabled_log.value
    }
  }
}

# Detection rules as code: one YAML file per rule in detections/, checked by scripts/check-detections.py (decision 0075).
locals {
  detections_dir = "${path.module}/../../../detections"
  detection_vars = {
    break_glass_object_ids = join(", ", [for id in data.terraform_remote_state.identity.outputs.break_glass_object_ids : "\"${id}\""])
  }
  detections = {
    for f in fileset(local.detections_dir, "*.yaml") : trimsuffix(f, ".yaml") => yamldecode(templatefile("${local.detections_dir}/${f}", local.detection_vars))
    if !endswith(f, ".samples.yaml")
  }
  iso_duration     = { m = "PT%sM", h = "PT%sH", d = "P%sD" }
  trigger_operator = { gt = "GreaterThan", lt = "LessThan", eq = "Equal", ne = "NotEqual" }
}

resource "azurerm_sentinel_alert_rule_scheduled" "rule" {
  for_each                   = local.detections
  provider                   = azurerm.security
  name                       = each.key
  display_name               = each.value.name
  description                = each.value.description
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  severity                   = each.value.severity
  query_frequency            = format(local.iso_duration[substr(each.value.queryFrequency, -1, 1)], trimsuffix(each.value.queryFrequency, substr(each.value.queryFrequency, -1, 1)))
  query_period               = format(local.iso_duration[substr(each.value.queryPeriod, -1, 1)], trimsuffix(each.value.queryPeriod, substr(each.value.queryPeriod, -1, 1)))
  trigger_operator           = local.trigger_operator[each.value.triggerOperator]
  trigger_threshold          = each.value.triggerThreshold
  tactics                    = each.value.tactics
  techniques                 = each.value.relevantTechniques
  query                      = each.value.query

  dynamic "entity_mapping" {
    for_each = try(each.value.entityMappings, [])
    content {
      entity_type = entity_mapping.value.entityType
      dynamic "field_mapping" {
        for_each = entity_mapping.value.fieldMappings
        content {
          identifier  = field_mapping.value.identifier
          column_name = field_mapping.value.columnName
        }
      }
    }
  }
}

moved {
  from = azurerm_sentinel_alert_rule_scheduled.break_glass
  to   = azurerm_sentinel_alert_rule_scheduled.rule["lz-break-glass-sign-in"]
}

# A read of incident evidence in any cloud by someone outside the forensics group (chain of custody, docs/runbooks/incident-response.md).
# Needs UEBA for IdentityInfo; without it no one counts as a reader, so every read alerts.
resource "azurerm_sentinel_alert_rule_scheduled" "evidence_read" {
  provider                   = azurerm.security
  name                       = "lz-evidence-read-outside-forensics"
  display_name               = "Incident evidence read outside the forensics group"
  description                = "Someone outside the forensics group read the evidence store. Check the incident's custody log for a hand-off; if there is none, treat it as a breach of custody."
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  severity                   = "High"
  query_frequency            = "PT15M"
  query_period               = "PT15M"
  trigger_operator           = "GreaterThan"
  trigger_threshold          = 0
  tactics                    = ["Collection"]
  techniques                 = ["T1530"]
  query                      = <<-KQL
    let groups = dynamic(${jsonencode(var.evidence_readers.entra_groups)});
    let readers = IdentityInfo
      | where TimeGenerated > ago(14d)
      | mv-expand Group = GroupMembership to typeof(string)
      | where Group in~ (groups)
      | distinct AccountObjectId, AccountUPN = tolower(AccountUPN);
    let aws = AWSCloudTrail
      | where EventSource == "s3.amazonaws.com" and ReadOnly == true
      | extend Store = tostring(parse_json(RequestParameters).bucketName), Item = tostring(parse_json(RequestParameters).key)
      | where Store startswith "${var.evidence_stores.aws_bucket_prefix}"
      | where UserIdentityArn !contains "${var.evidence_readers.aws_role}"
      | project TimeGenerated, Cloud = "AWS", Principal = UserIdentityArn, Store, Item, Operation = EventName, SourceIp = SourceIpAddress;
    let azure = StorageBlobLogs
      | where AccountName == "${var.evidence_stores.azure_account}" and Category == "StorageRead"
      | join kind=leftanti (readers | project RequesterObjectId = AccountObjectId) on RequesterObjectId
      | project TimeGenerated, Cloud = "Azure", Principal = coalesce(RequesterUpn, RequesterObjectId, RequesterAppId), Store = AccountName, Item = ObjectKey, Operation = OperationName, SourceIp = CallerIpAddress;
    let gcp = GCPAuditLogs
      | where ServiceName == "storage.googleapis.com" and LogName contains "data_access"
      | where MethodName in~ ("storage.objects.get", "storage.objects.list")
      | where GCPResourceName contains "${var.evidence_stores.gcp_bucket_suffix}"
      | extend Principal = tolower(PrincipalEmail)
      | join kind=leftanti (readers | project Principal = AccountUPN) on Principal
      | project TimeGenerated, Cloud = "GCP", Principal, Store = GCPResourceName, Item = GCPResourceName, Operation = MethodName, SourceIp = tostring(RequestMetadata.callerIp);
    union aws, azure, gcp
  KQL

  entity_mapping {
    entity_type = "Account"
    field_mapping {
      identifier  = "Name"
      column_name = "Principal"
    }
  }
  entity_mapping {
    entity_type = "IP"
    field_mapping {
      identifier  = "Address"
      column_name = "SourceIp"
    }
  }
}

# Defender XDR incidents and alerts (Defender for Endpoint, Identity, Office 365, Cloud Apps and Defender for Cloud) into Sentinel.
resource "azurerm_sentinel_data_connector_microsoft_threat_protection" "defender_xdr" {
  provider                   = azurerm.security
  name                       = "defender-xdr"
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
}

# AWS logs through Sentinel's AWS S3 connector, one per region and log type (decision 0040). The role ARNs and
# queue URLs come from each AWS 30-logging region's sentinel_feed output, passed in rather than read across clouds.
locals {
  aws_tables = { vpc_flow = "AWSVPCFlow", guardduty = "AWSGuardDuty", cloudtrail = "AWSCloudTrail" }
  aws_connectors = merge({}, [for region, feed in var.aws_feeds : {
    for type, url in feed.sqs_urls : "${region}-${replace(type, "_", "-")}" => { role_arn = feed.role_arn, table = local.aws_tables[type], url = url }
  }]...)
}

resource "azurerm_sentinel_data_connector_aws_s3" "aws" {
  provider                   = azurerm.security
  for_each                   = local.aws_connectors
  name                       = "aws-s3-${each.key}"
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  aws_role_arn               = each.value.role_arn
  destination_table          = each.value.table
  sqs_urls                   = [each.value.url]
}
