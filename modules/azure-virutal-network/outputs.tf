output "id" {
  value = azurerm_virtual_network.vnet.id
}

output "name" {
  value = azurerm_virtual_network.vnet.name
}

output "tags" {
  value = azurerm_virtual_network.vnet.tags
}

output "address_space" {
  value = azurerm_virtual_network.vnet.address_space
}

output "subnets_map" {
  value = { for o in azurerm_subnet.subnets : o.name => o.id }
}

output "resource_group_name" {
  value = azurerm_virtual_network.vnet.resource_group_name
}