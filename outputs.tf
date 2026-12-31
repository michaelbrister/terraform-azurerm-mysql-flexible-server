output "id" {
  description = "Id."
  value       = azurerm_mysql_flexible_server.this.id
}

output "name" {
  description = "Name."
  value       = azurerm_mysql_flexible_server.this.name
}

output "fqdn" {
  description = "Fqdn."
  value       = azurerm_mysql_flexible_server.this.fqdn
}

output "database_ids" {
  description = "Database ids."
  value       = { for k, v in azurerm_mysql_flexible_database.this : k => v.id }
}

output "monitor_metric_alert_ids" {
  description = "Monitor metric alert ids."
  value       = { for k, v in module.monitor_metric_alert : k => v.id }
}

output "diagnostic_setting_id" {
  description = "Diagnostic setting id."
  value       = one(module.diagnostics[*].id)
}

output "activity_alert_ids" {
  description = "Activity alert ids."
  value       = { for k, v in module.activity_alert : k => v.id }
}

output "private_endpoint_id" {
  description = "Optional endpoint resource ID."
  value       = one(module.private_endpoint[*].id)
}

output "private_endpoint_ip" {
  description = "Primary private endpoint address when configured."
  value       = one(module.private_endpoint[*].private_ip_address)
}
