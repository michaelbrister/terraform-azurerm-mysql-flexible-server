provider "azurerm" {
  features {}
}

module "example" {
  source                     = "../.."
  workload                   = "orders"
  environment                = "dev"
  resource_group_name        = "rg-orders"
  location                   = "eastus"
  administrator_password     = var.administrator_password
  databases                  = ["orders", "audit"]
  backup_retention_days      = 30
  private_endpoint_enabled   = true
  private_endpoint_subnet_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/virtualNetworks/vnet-orders/subnets/workloads"
  private_dns_zone_ids       = ["/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Network/privateDnsZones/privatelink.mysql.database.azure.com"]
  monitoring                 = { diagnostics = { workspace_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.OperationalInsights/workspaces/law-orders" } }
}
