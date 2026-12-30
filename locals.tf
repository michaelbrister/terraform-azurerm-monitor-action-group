locals {
  generated_name = lower(join("-", compact(["ag", var.workload, var.environment, var.location_short, var.instance])))
  name           = coalesce(var.name_override, local.generated_name)
  tags = merge(var.enable_default_tags ? {
    Environment = var.environment
    Workload    = var.workload
    ManagedBy   = "Terraform"
  } : {}, var.tags)
}

locals {
  receiver_names = concat(
    keys(var.email_receivers),
    keys(var.webhook_receivers),
    keys(var.sms_receivers),
    keys(var.arm_role_receivers),
    keys(var.logic_app_receivers),
    keys(var.azure_function_receivers),
    keys(var.event_hub_receivers),
  )
}
