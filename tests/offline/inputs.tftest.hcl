variables {
  workload               = "orders"
  environment            = "dev"
  resource_group_name    = "rg-orders"
  location               = "eastus"
  administrator_password = format("MockOnly!%d", 12345678)
}
run "naming" {
  command = plan
  assert {
    condition     = local.name == "${local.caf_prefix}-orders-dev"
    error_message = "Check generated name."
  }
}
run "invalid_high_availability_mode" {
  command = plan
  variables { high_availability_mode = "ZoneRedundant" }
  expect_failures = [var.high_availability_mode]
}
run "invalid_password_version" {
  command = plan
  variables { password_version = 0 }
  expect_failures = [var.password_version]
}
run "invalid_databases" {
  command = plan
  variables { databases = ["mysql"] }
  expect_failures = [var.databases]
}
