locals {
  module_name    = "log-analytics-module"
  common_tags = {
    creator             = "terraform"
    module_name         = local.module_name
  }
}

resource "azurerm_log_analytics_workspace" "log-analytics" {
  name                = var.workspace_name
  location            = var.location
  resource_group_name = var.rg_name
  sku                 = var.sku
  retention_in_days   = var.retention
  daily_quota_gb      = var.daily_quota_gb
  tags                = merge(var.tags, local.common_tags)
}

resource "azurerm_log_analytics_solution" "solution" {
  count                 = length(var.solutions)
  solution_name         = var.solutions[count.index].name
  location              = var.location
  resource_group_name   = var.rg_name
  workspace_resource_id = azurerm_log_analytics_workspace.log-analytics.id
  workspace_name        = azurerm_log_analytics_workspace.log-analytics.name
  plan {
    publisher = var.solutions[count.index].publisher
    product   = var.solutions[count.index].product
  }
}