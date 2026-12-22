# Chain of custody (issue 223): a read of the forensics stores by anyone outside the forensics group alerts.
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
    outputs = { break_glass_object_ids = ["00000000-0000-0000-0000-000000000021"] }
  }
}

run "evidence_read_alerts" {
  command = plan

  assert {
    condition     = azurerm_sentinel_alert_rule_scheduled.evidence_read.severity == "High" && azurerm_sentinel_alert_rule_scheduled.evidence_read.trigger_threshold == 0 && azurerm_sentinel_alert_rule_scheduled.evidence_read.query_frequency == "PT15M"
    error_message = "One read outside the forensics group raises a high alert within 15 minutes."
  }
  assert {
    condition = alltrue([for s in ["AWSCloudTrail", "StorageBlobLogs", "GCPAuditLogs", "union aws, azure, gcp"] :
    strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, s)])
    error_message = "The rule watches the evidence store in all three clouds."
  }
  assert {
    condition = alltrue([for s in ["\"lz-forensics-\"", "\"reeflzforensicssyd\"", "\"-sec-forensics-evidence\""] :
    strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, s)])
    error_message = "The rule names each cloud's forensics store."
  }
  assert {
    condition = (strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, "!contains \"AWSReservedSSO_lz-security_\"")
      && strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, "[\"cld-security\",\"cld-security-eligible\"]")
    && length(regexall("kind=leftanti", azurerm_sentinel_alert_rule_scheduled.evidence_read.query)) == 2)
    error_message = "Only the forensics group is left out: its AWS role, and its Entra groups for Azure and GCP."
  }
  assert {
    condition = (strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, "ReadOnly == true")
      && strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, "Category == \"StorageRead\"")
    && strcontains(azurerm_sentinel_alert_rule_scheduled.evidence_read.query, "\"storage.objects.get\""))
    error_message = "The rule matches reads, not the SOC's writes."
  }
}

run "evidence_readers_never_empty" {
  command = plan
  variables {
    evidence_readers = { entra_groups = [], aws_role = "AWSReservedSSO_lz-security_" }
  }
  expect_failures = [var.evidence_readers]
}
