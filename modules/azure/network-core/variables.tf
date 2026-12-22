variable "location" {
  description = "Home region for global resources."
  type        = string
}

variable "resource_group_name" {
  description = "Connectivity resource group (created here)."
  type        = string
}

variable "dns_resource_group_name" {
  description = "Resource group for the private DNS zones, the name the ALZ DNS policy expects."
  type        = string
}

variable "ddos_plan_name" {
  description = "DDoS Network Protection plan name, the one the ALZ policy defaults point at."
  type        = string
}

variable "ip_plan" {
  description = "Azure part of the IP plan: region => { block, environments = { env => cidr } }."
  type = map(object({
    block        = string
    environments = map(string)
  }))
}

variable "azure_block" {
  description = "Azure's /11."
  type        = string
}

variable "regions" {
  description = "Region folder => Azure location."
  type        = map(string)
}

variable "landing_zones_mg_id" {
  description = "Management group AVNM manages: the group intermediate root."
  type        = string
}

variable "internal_zone" {
  description = "Azure's internal DNS zone."
  type        = string
  default     = "azure.reef.internal"
}

variable "private_link_zones" {
  description = "Private Link DNS zones held centrally in infra-connectivity."
  type        = list(string)
  default = [
    "privatelink.blob.core.windows.net", "privatelink.file.core.windows.net", "privatelink.queue.core.windows.net",
    "privatelink.table.core.windows.net", "privatelink.dfs.core.windows.net", "privatelink.vaultcore.azure.net",
    "privatelink.managedhsm.azure.net", "privatelink.azurecr.io", "privatelink.cognitiveservices.azure.com",
    "privatelink.openai.azure.com", "privatelink.services.ai.azure.com", "privatelink.search.windows.net",
    "privatelink.documents.azure.com", "privatelink.postgres.database.azure.com", "privatelink.database.windows.net",
    "privatelink.servicebus.windows.net", "privatelink.azure-api.net", "privatelink.monitor.azure.com",
    "privatelink.oms.opinsights.azure.com", "privatelink.ods.opinsights.azure.com", "privatelink.agentsvc.azure-automation.net",
    "privatelink.azurewebsites.net", "privatelink.siteRecovery.windowsazure.com", "privatelink.prod.migration.windowsazure.com",
  ]
}

variable "blocked_ports" {
  description = "Inbound ports AVNM security admin rules deny from the internet; team NSGs can't override them."
  type        = list(string)
  default     = ["20-23", "135", "139", "445", "1433", "3306", "3389", "5432", "5985-5986"]
}

variable "tags" {
  description = "Tags from modules/shared/tags."
  type        = map(string)
  default     = {}
}
