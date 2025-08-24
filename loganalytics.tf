module "log_analytics_ws" {
  source         = "./modules/azure-log-analytics"
  workspace_name = var.log_analytics_ws_name
  rg_name        = data.azurerm_resource_group.sebt_react_rg.name
  location       = data.azurerm_resource_group.sebt_react_rg.location
  retention      = 90
}