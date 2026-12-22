# Group guardrails (docs/standards/guardrails.md): custom definitions from policies/guardrails/azure plus built-ins, one policy set per GR.
locals {
  tenant_root = "/providers/Microsoft.Management/managementGroups/${module.config.tenant_id}"
  policy_dir  = "${path.module}/../../../policies/guardrails/azure"
  custom      = { for f in fileset(local.policy_dir, "GR-*.json") : trimsuffix(f, ".json") => jsondecode(file("${local.policy_dir}/${f}")) }

  builtin = {
    allowed_locations    = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
    allowed_rg_locations = "/providers/Microsoft.Authorization/policyDefinitions/e765b5de-1225-4ba3-bd56-1ac6695af988"
    nic_no_public_ip     = "/providers/Microsoft.Authorization/policyDefinitions/83a86a26-fd1f-447c-b59d-e51f44264114"
    storage_no_public    = "/providers/Microsoft.Authorization/policyDefinitions/4fa4b6c0-31ca-4c0d-b10d-24b96f62a751"
    storage_cmk          = "/providers/Microsoft.Authorization/policyDefinitions/6fac406b-40ca-413b-bf8e-0bf964659c25"
    inherit_rg_tag       = "/providers/Microsoft.Authorization/policyDefinitions/ea3f2387-9b95-492a-a190-fcdc54f7b070"
    secure_transfer      = "/providers/Microsoft.Authorization/policyDefinitions/404c3081-a854-4457-ae30-26a93ef643f9"
    storage_min_tls      = "/providers/Microsoft.Authorization/policyDefinitions/fe83a0eb-a853-422d-aac2-1bffd182c5d0"
    vm_backup            = "/providers/Microsoft.Authorization/policyDefinitions/013e242c-8828-4970-87b3-ab247555486d"
    ai_no_local_auth     = "/providers/Microsoft.Authorization/policyDefinitions/71ef260a-8f18-47b7-abcb-62d0673d94dc"
    allowed_types        = "/providers/Microsoft.Authorization/policyDefinitions/a08ec900-254a-4555-9bf5-e42af04b5c5c"
  }

  approved_types = yamldecode(file("${local.policy_dir}/approved-services.yaml")).resourceTypes

  required_tags = jsondecode(file("${local.policy_dir}/GR-07-require-tags.json")).properties.parameters.tagNames.defaultValue

  # Each GR: where it is assigned (management group key), its policies, and whether it modifies resources.
  guardrails = {
    "GR-01" = {
      title = "Allowed regions only", scope = "root", modify = false
      policies = [
        { ref = "locations", id = local.builtin.allowed_locations, parameters = { listOfAllowedLocations = { value = concat(var.allowed_locations, ["global"]) } } },
        { ref = "rg-locations", id = local.builtin.allowed_rg_locations, parameters = { listOfAllowedLocations = { value = var.allowed_locations } } },
      ]
    }
    "GR-02" = {
      title = "No direct internet", scope = "corp", modify = false
      policies = [
        { ref = "public-ip", id = azurerm_policy_definition.custom["GR-02-deny-public-ip"].id, parameters = {} },
        { ref = "nic-public-ip", id = local.builtin.nic_no_public_ip, parameters = {} },
      ]
    }
    "GR-03" = {
      title    = "No public storage", scope = "root", modify = false
      policies = [{ ref = "storage-public", id = local.builtin.storage_no_public, parameters = { effect = { value = "Deny" } } }]
    }
    "GR-04" = {
      title    = "Encryption with group-owned keys", scope = "root", modify = false
      policies = [{ ref = "storage-cmk", id = local.builtin.storage_cmk, parameters = { effect = { value = "Audit" } } }]
    }
    "GR-06" = {
      title    = "Logs can't be turned off", scope = "root", modify = false
      policies = [{ ref = "diag-delete", id = azurerm_policy_definition.custom["GR-06-deny-diag-delete"].id, parameters = {} }]
    }
    "GR-07" = {
      title = "Required tags", scope = "root", modify = true
      policies = concat(
        [{ ref = "rg-tags", id = azurerm_policy_definition.custom["GR-07-require-tags"].id, parameters = {} }],
        var.enforce_app_code_tag ? [{ ref = "app-code", id = azurerm_policy_definition.custom["GR-07-app-code"].id, parameters = {} }] : [],
        [for t in local.required_tags : { ref = "inherit-${t}", id = local.builtin.inherit_rg_tag, parameters = { tagName = { value = t } } }]
      )
    }
    "GR-08" = {
      title    = "Customer data stays in Australia", scope = "root", modify = false
      policies = [{ ref = "residency", id = azurerm_policy_definition.custom["GR-08-data-residency"].id, parameters = {} }]
    }
    "GR-09" = {
      title    = "No long-lived keys", scope = "root", modify = false
      policies = [{ ref = "ai-local-auth", id = local.builtin.ai_no_local_auth, parameters = { effect = { value = "Deny" } } }]
    }
    "GR-10" = {
      title = "Encryption in transit", scope = "root", modify = false
      policies = [
        { ref = "secure-transfer", id = local.builtin.secure_transfer, parameters = { effect = { value = "Deny" } } },
        { ref = "storage-tls", id = local.builtin.storage_min_tls, parameters = { effect = { value = "Deny" }, minimumTlsVersion = { value = "TLS1_2" } } },
      ]
    }
  }

  guardrails_phase_two = {
    "GR-11" = {
      title    = "Approved services only", scope = "landing_zones", modify = false
      policies = [{ ref = "resource-types", id = local.builtin.allowed_types, parameters = { listOfResourceTypesAllowed = { value = local.approved_types } } }]
    }
    "GR-13" = {
      title    = "Approved AI models only", scope = "root", modify = false
      policies = [{ ref = "ai-models", id = azurerm_policy_definition.custom["GR-13-approved-ai-models"].id, parameters = {} }]
    }
    "GR-14" = {
      title    = "Backups on by tier", scope = "landing_zones", modify = false
      policies = [{ ref = "vm-backup", id = local.builtin.vm_backup, parameters = { effect = { value = "AuditIfNotExists" } } }]
    }
  }

  # Transitional is left out of root assignments; 60-transitional assigns the same sets there in DoNotEnforce.
  # Canary always gets every GR; the group gets it in DoNotEnforce at live-audit and enforced at live.
  all_guardrails = merge(local.guardrails, local.guardrails_phase_two)
  assignments = merge(
    { for gr, g in local.all_guardrails : "canary/${gr}" => merge(g, { gr = gr, mg = local.cmg_id[g.scope], enforce = var.guardrail_stages[gr] != "canary-audit", not_scopes = g.scope == "root" ? [local.cmg_id.transitional] : [] }) },
    { for gr, g in local.all_guardrails : "live/${gr}" => merge(g, { gr = gr, mg = local.mg_id[g.scope], enforce = var.guardrail_stages[gr] == "live", not_scopes = g.scope == "root" ? [local.mg_id.transitional] : [] }) if contains(["live-audit", "live"], var.guardrail_stages[gr]) }
  )
}

resource "azurerm_policy_definition" "custom" {
  for_each            = local.custom
  name                = each.value.name
  management_group_id = local.tenant_root
  display_name        = each.value.properties.displayName
  description         = each.value.properties.description
  policy_type         = "Custom"
  mode                = each.value.properties.mode
  metadata            = jsonencode(each.value.properties.metadata)
  parameters          = jsonencode(each.value.properties.parameters)
  policy_rule         = jsonencode(each.value.properties.policyRule)
}

resource "azurerm_management_group_policy_set_definition" "guardrail" {
  for_each            = local.all_guardrails
  name                = lower(each.key)
  management_group_id = local.tenant_root
  display_name        = "${each.key} ${each.value.title}"
  policy_type         = "Custom"
  metadata            = jsonencode({ category = "Guardrails", grId = each.key })

  dynamic "policy_definition_reference" {
    for_each = each.value.policies
    content {
      policy_definition_id = policy_definition_reference.value.id
      reference_id         = policy_definition_reference.value.ref
      parameter_values     = jsonencode(policy_definition_reference.value.parameters)
    }
  }
}

resource "azurerm_management_group_policy_assignment" "guardrail" {
  for_each             = local.assignments
  name                 = lower(each.value.gr)
  display_name         = "${each.value.gr} ${each.value.title}"
  management_group_id  = each.value.mg
  policy_definition_id = azurerm_management_group_policy_set_definition.guardrail[each.value.gr].id
  enforce              = each.value.enforce
  not_scopes           = each.value.not_scopes
  location             = each.value.modify ? var.location : null
  metadata             = jsonencode({ grId = each.value.gr, stage = var.guardrail_stages[each.value.gr] })

  dynamic "identity" {
    for_each = each.value.modify ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [azurerm_user_assigned_identity.remediation.id]
    }
  }

  non_compliance_message {
    content = "${each.value.gr}: ${each.value.title}. See docs/standards/guardrails.md."
  }
}

# One identity for every guardrail that fixes resources, rather than one per assignment.
resource "azurerm_resource_group" "policy" {
  name     = "rg-lz-policy-syd"
  location = var.location
  tags     = module.tags.tags
}

resource "azurerm_user_assigned_identity" "remediation" {
  name                = "id-lz-policy-remediation"
  resource_group_name = azurerm_resource_group.policy.name
  location            = var.location
  tags                = module.tags.tags
}

resource "azurerm_role_assignment" "guardrail_remediation" {
  for_each             = toset(distinct([for a in local.assignments : a.mg if a.modify]))
  scope                = each.value
  role_definition_name = "Tag Contributor"
  principal_id         = azurerm_user_assigned_identity.remediation.principal_id
  principal_type       = "ServicePrincipal"
}

# Australian Government ISM PROTECTED, for compliance reporting in Defender for Cloud (MCSB comes with ALZ).
resource "azurerm_management_group_policy_assignment" "ism_protected" {
  name                 = "ism-protected"
  display_name         = "Australian Government ISM PROTECTED"
  management_group_id  = local.mg_id.root
  policy_definition_id = "/providers/Microsoft.Authorization/policySetDefinitions/27272c0b-c225-4cc3-b8b0-f2534b093077"
  enforce              = true
}
