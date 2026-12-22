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

# Any break-glass sign-in pages the SOC (docs/spec/identity.md section 5).
resource "azurerm_sentinel_alert_rule_scheduled" "break_glass" {
  provider                   = azurerm.security
  name                       = "lz-break-glass-sign-in"
  display_name               = "Break-glass account sign-in"
  description                = "A break-glass account signed in. Confirm an incident ticket exists, then rotate its credentials."
  log_analytics_workspace_id = azurerm_sentinel_log_analytics_workspace_onboarding.this.workspace_id
  severity                   = "High"
  query_frequency            = "PT5M"
  query_period               = "PT5M"
  trigger_operator           = "GreaterThan"
  trigger_threshold          = 0
  tactics                    = ["InitialAccess", "PrivilegeEscalation"]
  techniques                 = ["T1078"]
  query                      = <<-KQL
    SigninLogs
    | where UserId in (${join(", ", [for id in data.terraform_remote_state.identity.outputs.break_glass_object_ids : "\"${id}\""])})
    | project TimeGenerated, UserPrincipalName, IPAddress, Location, ResultType, AppDisplayName
  KQL

  entity_mapping {
    entity_type = "Account"
    field_mapping {
      identifier  = "FullName"
      column_name = "UserPrincipalName"
    }
  }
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
