mock_provider "azurerm" {}
variables {
  workload               = "orders"
  environment            = "dev"
  resource_group_name    = "rg-orders"
  location               = "eastus"
  administrator_password = format("MockOnly!%d", 12345678)
}
run "defaults" {
  command = plan
  assert {
    condition     = azurerm_mysql_flexible_server.this.administrator_password_wo_version == 1 && azurerm_mysql_flexible_server.this.backup_retention_days == 14 && azurerm_mysql_flexible_server.this.public_network_access == "Disabled"
    error_message = "Unexpected defaults configuration."
  }
}
run "complete" {
  command = plan
  variables {
    databases                  = ["orders", "audit"]
    backup_retention_days      = 30
    private_endpoint_enabled   = true
    private_endpoint_subnet_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/workloads"
    private_dns_zone_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/privateDnsZones/privatelink.mysql.database.azure.com"]
    monitoring                 = { diagnostics = { workspace_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders" } }
  }
  assert {
    condition     = length(output.database_ids) == 2 && azurerm_mysql_flexible_server.this.backup_retention_days == 30 && length(module.private_endpoint) == 1 && length(module.diagnostics) == 1
    error_message = "Unexpected complete configuration."
  }
}
