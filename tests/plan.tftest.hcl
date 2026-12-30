mock_provider "azurerm" {}

variables {
  workload            = "Orders"
  environment         = "dev"
  location_short      = "eus"
  instance            = "01"
  resource_group_name = "rg-orders-dev-eus-01"
  short_name          = "orders-dev"
}

run "receiver_defaults" {
  command = plan
  assert {
    condition     = output.name == "ag-orders-dev-eus-01" && azurerm_monitor_action_group.this.enabled && length(azurerm_monitor_action_group.this.email_receiver) == 0
    error_message = "Unexpected action group defaults."
  }
}
run "receiver_mapping" {
  command = plan
  variables {
    enabled           = false
    email_receivers   = { operations = "ops@example.com" }
    webhook_receivers = { incident = "https://example.invalid/incident" }
    tags              = { ManagedBy = "platform" }
  }
  assert {
    condition = (
      !azurerm_monitor_action_group.this.enabled &&
      one(azurerm_monitor_action_group.this.email_receiver).email_address == "ops@example.com" &&
      one(azurerm_monitor_action_group.this.email_receiver).use_common_alert_schema &&
      one(azurerm_monitor_action_group.this.webhook_receiver).service_uri == "https://example.invalid/incident" &&
      azurerm_monitor_action_group.this.tags.ManagedBy == "platform"
    )
    error_message = "Receiver routing, schema or tag override changed."
  }
}

run "mixed_receivers" {
  command = plan
  variables {
    short_name               = null
    enable_default_tags      = false
    sms_receivers            = { urgent = { country_code = "1", phone_number = "2025550100" } }
    arm_role_receivers       = { admin = { role_id = "11111111-1111-4111-8111-111111111111" } }
    webhook_receivers        = { incident = "https://example.invalid/hook" }
    webhook_auth             = { incident = { object_id = "11111111-1111-4111-8111-111111111111" } }
    receiver_schema          = { incident = false }
    event_hub_receivers      = { stream = { event_hub_namespace = "ns-orders", event_hub_name = "alerts" } }
    logic_app_receivers      = { workflow = { resource_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Logic/workflows/alerts", callback_url = "https://example.invalid/callback" } }
    azure_function_receivers = { handle = { function_app_resource_id = "/subscriptions/11111111-1111-4111-8111-111111111111/resourceGroups/rg-orders/providers/Microsoft.Web/sites/handlers", function_name = "handle", http_trigger_url = "https://example.invalid/function" } }
  }
  assert {
    condition     = length(output.receiver_names) == 6 && length(output.short_name) <= 12 && !one(azurerm_monitor_action_group.this.webhook_receiver).use_common_alert_schema && length(one(azurerm_monitor_action_group.this.webhook_receiver).aad_auth) == 1 && length(azurerm_monitor_action_group.this.tags) == 0
    error_message = "Unexpected generated name, tags or receiver settings."
  }
}

run "duplicate_receiver" {
  command = plan
  variables {
    email_receivers = { Ops = "ops@example.com" }
    sms_receivers   = { ops = { country_code = "1", phone_number = "2025550100" } }
  }
  expect_failures = [azurerm_monitor_action_group.this]
}
