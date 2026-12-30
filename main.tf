resource "azurerm_monitor_action_group" "this" {
  name                = local.name
  resource_group_name = var.resource_group_name
  enabled             = var.enabled
  tags                = local.tags
  location            = var.location
  short_name          = coalesce(var.short_name, substr(local.name, 0, 12))

  lifecycle {
    precondition {
      condition     = alltrue([for name in local.receiver_names : trimspace(name) != ""]) && length(distinct([for name in local.receiver_names : lower(name)])) == length(local.receiver_names)
      error_message = "Receiver names must be nonblank and unique across receiver types."
    }
  }

  dynamic "email_receiver" {
    for_each = var.email_receivers
    content {
      name                    = email_receiver.key
      email_address           = email_receiver.value
      use_common_alert_schema = lookup(var.receiver_schema, email_receiver.key, var.use_common_alert_schema)
    }
  }

  dynamic "webhook_receiver" {
    for_each = var.webhook_receivers
    content {
      name        = webhook_receiver.key
      service_uri = webhook_receiver.value
      dynamic "aad_auth" {
        for_each = lookup(var.webhook_auth, webhook_receiver.key, null)[*]
        content {
          object_id      = aad_auth.value.object_id
          identifier_uri = aad_auth.value.identifier_uri
          tenant_id      = aad_auth.value.tenant_id
        }
      }
      use_common_alert_schema = lookup(var.receiver_schema, webhook_receiver.key, var.use_common_alert_schema)
    }
  }

  dynamic "sms_receiver" {
    for_each = var.sms_receivers
    content {
      name         = sms_receiver.key
      country_code = sms_receiver.value.country_code
      phone_number = sms_receiver.value.phone_number
    }
  }

  dynamic "arm_role_receiver" {
    for_each = var.arm_role_receivers
    content {
      name                    = arm_role_receiver.key
      role_id                 = arm_role_receiver.value.role_id
      use_common_alert_schema = lookup(var.receiver_schema, arm_role_receiver.key, var.use_common_alert_schema)
    }
  }

  dynamic "logic_app_receiver" {
    for_each = var.logic_app_receivers
    content {
      name                    = logic_app_receiver.key
      resource_id             = logic_app_receiver.value.resource_id
      callback_url            = logic_app_receiver.value.callback_url
      use_common_alert_schema = lookup(var.receiver_schema, logic_app_receiver.key, var.use_common_alert_schema)
    }
  }

  dynamic "azure_function_receiver" {
    for_each = var.azure_function_receivers
    content {
      name                     = azure_function_receiver.key
      function_app_resource_id = azure_function_receiver.value.function_app_resource_id
      function_name            = azure_function_receiver.value.function_name
      http_trigger_url         = azure_function_receiver.value.http_trigger_url
      use_common_alert_schema  = lookup(var.receiver_schema, azure_function_receiver.key, var.use_common_alert_schema)
    }
  }

  dynamic "event_hub_receiver" {
    for_each = var.event_hub_receivers
    content {
      name                    = event_hub_receiver.key
      event_hub_namespace     = event_hub_receiver.value.event_hub_namespace
      event_hub_name          = event_hub_receiver.value.event_hub_name
      subscription_id         = event_hub_receiver.value.subscription_id
      tenant_id               = event_hub_receiver.value.tenant_id
      use_common_alert_schema = lookup(var.receiver_schema, event_hub_receiver.key, var.use_common_alert_schema)
    }
  }
}
