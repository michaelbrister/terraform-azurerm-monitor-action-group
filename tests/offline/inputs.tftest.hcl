variables {
  workload            = "Orders"
  environment         = "dev"
  location_short      = "eus"
  instance            = "01"
  resource_group_name = "rg-orders-dev-eus-01"
  short_name          = "orders-dev"
}

run "generated_name" {
  command = plan
  assert {
    condition     = local.name == "ag-orders-dev-eus-01"
    error_message = "Generated name changed."
  }
}
run "custom_name" {
  command = plan
  variables { name_override = "custom-name" }
  assert {
    condition     = local.name == "custom-name"
    error_message = "Explicit name ignored."
  }
}

run "long_short_name" {
  command = plan
  variables { short_name = "1234567890123" }
  expect_failures = [var.short_name]
}

run "invalid_email" {
  command = plan
  variables { email_receivers = { ops = "missing-at-sign" } }
  expect_failures = [var.email_receivers]
}

run "insecure_webhook" {
  command = plan
  variables { webhook_receivers = { ops = "http://example.invalid" } }
  expect_failures = [var.webhook_receivers]
}
