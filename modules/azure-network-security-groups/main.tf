locals {
  module_name    = "network_security_group"
  common_tags = {
    creator             = "terraform"
    module_name         = local.module_name
  }
}
resource "azurerm_network_security_group" "nsg" {
  name                = var.nsg_name
  location            = var.resource_group.location
  resource_group_name = var.resource_group.name

  tags = merge(var.tags, local.common_tags)

}
resource "azurerm_network_security_rule" "nsg_rules" {
  for_each                                   = var.connections
  network_security_group_name                = azurerm_network_security_group.nsg.name
  resource_group_name                        = var.resource_group.name
  name                                       = lookup(each.value, "name", "Rule_${lookup(each.value, "priority")}")
  description                                = lookup(each.value, "description", null)
  protocol                                   = title(lower(lookup(each.value, "protocol", "tcp")))
  source_port_range                          = lookup(each.value, "source_port_range", can(lookup(each.value, "source_port_ranges")) ? null : "*")
  source_port_ranges                         = lookup(each.value, "source_port_ranges", null)
  destination_port_range                     = lookup(each.value, "destination_port_range", can(lookup(each.value, "destination_port_ranges")) ? null : "*")
  destination_port_ranges                    = lookup(each.value, "destination_port_ranges", null)
  source_address_prefix                      = lookup(each.value, "source_address_prefix", can(lookup(each.value, "source_address_prefixes")) || can(lookup(each.value, "source_application_security_group_ids")) ? null : "VirtualNetwork")
  source_address_prefixes                    = lookup(each.value, "source_address_prefixes", null)
  destination_address_prefix                 = lookup(each.value, "destination_address_prefix", can(lookup(each.value, "destination_address_prefixes")) || can(lookup(each.value, "destination_application_security_group_ids")) ? null : "VirtualNetwork")
  destination_address_prefixes               = lookup(each.value, "destination_address_prefixes", null)
  source_application_security_group_ids      = lookup(each.value, "source_application_security_group_ids", [])
  destination_application_security_group_ids = lookup(each.value, "destination_application_security_group_ids", [])
  access                                     = title(lower(lookup(each.value, "access", "Allow")))
  priority                                   = lookup(each.value, "priority")
  direction                                  = title(lower(lookup(each.value, "direction", "Inbound")))
}

resource "azurerm_monitor_diagnostic_setting" "mondiags" {
  count                      = var.enable_logging ? 1 : 0
  name                       = "mondiag-${azurerm_network_security_group.nsg.name}"
  target_resource_id         = azurerm_network_security_group.nsg.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = var.logging != null ? var.logging : []
    content {
      category = enabled_log.value

    }
  }
  dynamic "enabled_log" {
    for_each = var.logging == null ? [1] : []
    content {
      category_group = "allLogs"
    }

  }
}
