data "azurerm_resource_group" "sebt_react_rg" {
  name = var.sebt_rg_name
}

output "id" {
  value = data.azurerm_resource_group.sebt_react_rg.id
}

output "name" {
  value = data.azurerm_resource_group.sebt_react_rg.name
}

output "location" {
  value = data.azurerm_resource_group.sebt_react_rg.location
}