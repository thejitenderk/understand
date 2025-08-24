locals {
  module_name    = "virtual_network"
  common_tags = {
    creator             = "terraform"
    module_name         = local.module_name
  }
}

resource "azurerm_virtual_network" "vnet" {
  name                = var.name
  resource_group_name = var.resource_group_name
  address_space       = var.address_space
  location            = var.location
  tags                = merge(var.tags, local.common_tags)

  dynamic "ddos_protection_plan" {
    for_each = var.ddos_protection_plan == null ? toset([]) : [
    var.ddos_protection_plan]
    content {
      id     = var.ddos_protection_plan
      enable = true
    }
  }
}

resource "azurerm_subnet" "subnets" {
  for_each                                       = var.subnets
  name                                           = each.value["subnet_name"]
  resource_group_name                            = var.resource_group_name
  virtual_network_name                           = azurerm_virtual_network.vnet.name
  address_prefixes                               = each.value["subnet_cidr"]
  service_endpoints                              = lookup(each.value,"service_endpoint",[])
  private_endpoint_network_policies              = lookup(each.value,"private_endpoint_network_policies","Disabled")
  private_link_service_network_policies_enabled  = lookup(each.value,"enforce_private_link_service", false)

  dynamic "delegation" {
    for_each = lookup(each.value,"delegation_name","") == "" ? toset([]) : ["true"]
    content {
      name = lookup(each.value,"delegation_name","")
      service_delegation {
        name    = lookup(each.value,"delegation_service","")
        actions = lookup(each.value,"delegation_actions",[])
      }
    }
  }
}

resource "azurerm_monitor_diagnostic_setting" "mondiag" {
  count                      = var.mondiag_enabled == false ? 0 : 1
  name                       = var.diag_name
  target_resource_id         = azurerm_virtual_network.vnet.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = var.logging
    content {
      category = enabled_log.value.name
    }
  }

  dynamic "metric" {
    for_each = var.metrics_enabled == false ? [] : [1]
    content {
      category = "AllMetrics"
    }
  }
}
