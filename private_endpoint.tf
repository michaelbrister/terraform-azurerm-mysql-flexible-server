module "private_endpoint" {
  source = "git::https://github.com/michaelbrister/terraform-azurerm-private-endpoint.git?ref=v0.1.0"
  count  = var.private_endpoint_enabled ? 1 : 0

  workload            = "mysql-${var.workload}"
  environment         = var.environment
  location_short      = var.location_short
  instance            = var.instance
  resource_group_name = var.resource_group_name
  location            = var.location
  tags                = var.tags
  enable_default_tags = var.enable_default_tags

  subnet_id                      = var.private_endpoint_subnet_id
  connection_name                = "psc-${azurerm_mysql_flexible_server.this.name}"
  private_connection_resource_id = azurerm_mysql_flexible_server.this.id
  subresource_names              = ["mysqlServer"]
  zone_group_name                = "pdz-group-mysql"
  private_dns_zone_ids           = var.private_dns_zone_ids
}
