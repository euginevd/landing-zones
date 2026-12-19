# Shared mock data for the azapi provider. Fictional IDs only.
mock_data "azapi_client_config" {
  defaults = {
    tenant_id                = "00000000-0000-0000-0000-00000000a7e0"
    subscription_id          = "00000000-0000-0000-0000-000000000101"
    subscription_resource_id = "/subscriptions/00000000-0000-0000-0000-000000000101"
    object_id                = "00000000-0000-0000-0000-0000000000a1"
  }
}

mock_resource "azapi_resource" {
  defaults = {
    id     = "/subscriptions/00000000-0000-0000-0000-000000000101/resourceGroups/rg-mock/providers/Microsoft.Resources/deployments/mock"
    output = {}
  }
}
