# Shared mock data for the azuread provider. Fictional IDs only.
mock_data "azuread_client_config" {
  defaults = {
    client_id = "00000000-0000-0000-0000-00000000c11e"
    object_id = "00000000-0000-0000-0000-0000000000a1"
    tenant_id = "00000000-0000-0000-0000-00000000a7e0"
  }
}

mock_resource "azuread_group" {
  defaults = {
    object_id = "00000000-0000-0000-0000-000000000001"
    id        = "/groups/00000000-0000-0000-0000-000000000001"
  }
}

mock_resource "azuread_application" {
  defaults = {
    client_id = "00000000-0000-0000-0000-000000000002"
    object_id = "00000000-0000-0000-0000-000000000003"
    id        = "/applications/00000000-0000-0000-0000-000000000003"
  }
}

mock_resource "azuread_service_principal" {
  defaults = {
    object_id = "00000000-0000-0000-0000-000000000004"
    id        = "/servicePrincipals/00000000-0000-0000-0000-000000000004"
  }
}

mock_data "azuread_service_principal" {
  defaults = {
    object_id = "00000000-0000-0000-0000-000000000005"
    id        = "/servicePrincipals/00000000-0000-0000-0000-000000000005"
  }
}

mock_data "azuread_group" {
  defaults = {
    object_id = "00000000-0000-0000-0000-000000000006"
    id        = "/groups/00000000-0000-0000-0000-000000000006"
  }
}

mock_resource "azuread_user" {
  defaults = {
    object_id = "00000000-0000-0000-0000-000000000021"
  }
}
