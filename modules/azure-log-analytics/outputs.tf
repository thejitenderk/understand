output "id" {
  value = azurerm_log_analytics_workspace.log-analytics.id
}

output "workspace_id" {
  value = azurerm_log_analytics_workspace.log-analytics.workspace_id
}

output "primary_shared_key" {
  value = azurerm_log_analytics_workspace.log-analytics.primary_shared_key
}

output "secondary_shared_key" {
  value = azurerm_log_analytics_workspace.log-analytics.secondary_shared_key
}

output "workspace_name" {
  value = azurerm_log_analytics_workspace.log-analytics.name
}
