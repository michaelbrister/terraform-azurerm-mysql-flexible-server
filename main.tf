resource "azurerm_mysql_flexible_server" "this" {
  name                              = local.name
  resource_group_name               = var.resource_group_name
  location                          = var.location
  tags                              = local.tags
  version                           = var.engine_version
  sku_name                          = var.sku_name
  administrator_login               = var.administrator_login
  administrator_password_wo         = var.administrator_password
  administrator_password_wo_version = var.password_version
  backup_retention_days             = var.backup_retention_days
  geo_redundant_backup_enabled      = var.geo_redundant_backup_enabled
  dynamic "high_availability" {
    for_each = var.high_availability_mode[*]
    content { mode = high_availability.value }
  }
  storage {
    size_gb           = var.storage_gb
    auto_grow_enabled = true
  }
  public_network_access = var.public_network_access_enabled ? "Enabled" : "Disabled"
}
