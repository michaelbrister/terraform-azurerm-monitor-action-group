variable "workload" {
  description = "Short workload or application name used in CAF naming (ag-<workload>-<environment>[-region][-instance])."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.workload))) && !strcontains(var.workload, "--")
    error_message = "workload must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "environment" {
  description = "Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9](?:[a-z0-9-]*[a-z0-9])?$", lower(var.environment))) && !strcontains(var.environment, "--")
    error_message = "environment must contain only alphanumeric characters and single hyphens, and cannot start or end with a hyphen."
  }
}

variable "location_short" {
  description = "Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter."
  type        = string
  default     = null

  validation {
    condition     = var.location_short == null ? true : can(regex("^[a-z0-9]{2,8}$", lower(var.location_short)))
    error_message = "location_short must be 2 to 8 alphanumeric characters (e.g., eus, eus2, weu)."
  }
}

variable "instance" {
  description = "Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01)."
  type        = string
  default     = null

  validation {
    condition     = var.instance == null ? true : can(regex("^[a-z0-9]{1,6}$", lower(var.instance)))
    error_message = "instance must be 1 to 6 alphanumeric characters (e.g., 001)."
  }
}


variable "resource_group_name" {
  description = "Resource group that owns this Azure Monitor resource."
  type        = string
}

variable "name_override" {
  description = "Explicit resource name in place of the generated name."
  type        = string
  default     = null
  validation {
    condition     = var.name_override == null ? true : trimspace(var.name_override) != ""
    error_message = "name_override cannot be blank."
  }
}

variable "enabled" {
  description = "Enable the resource without changing its Terraform address."
  type        = bool
  default     = true
  nullable    = false
}

variable "tags" {
  description = "Tags merged over the workload, environment and Terraform defaults."
  type        = map(string)
  default     = {}
  nullable    = false
}

variable "short_name" {
  description = "Action group display name used in notifications, up to 12 characters."
  type        = string
  default     = null
  validation {
    condition     = var.short_name == null ? true : length(trimspace(var.short_name)) > 0 && length(var.short_name) <= 12
    error_message = "short_name must be nonblank and at most 12 characters."
  }
}

variable "location" {
  description = "Azure region for the action group."
  type        = string
  default     = "global"
}

variable "email_receivers" {
  description = "Email addresses keyed by receiver name."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = alltrue([for name, address in var.email_receivers : trimspace(name) != "" && can(regex("^[^@[:space:]]+@[^@[:space:]]+$", address))])
    error_message = "Each email receiver needs a name and a valid email address."
  }
}

variable "webhook_receivers" {
  description = "HTTPS endpoints keyed by receiver name. Keep secrets out of URLs."
  type        = map(string)
  default     = {}
  nullable    = false
  validation {
    condition     = alltrue([for name, uri in var.webhook_receivers : trimspace(name) != "" && can(regex("^https://[^/[:space:]]+", uri)) && !contains(keys(var.email_receivers), name)])
    error_message = "Use HTTPS and unique, nonblank receiver names across email and webhooks."
  }
}

variable "use_common_alert_schema" {
  description = "Use Azure Monitor's common payload for all receivers."
  type        = bool
  default     = true
  nullable    = false
}

variable "enable_default_tags" {
  description = "Include workload, environment and management tags."
  type        = bool
  default     = true
  nullable    = false
}

variable "sms_receivers" {
  description = "Sms destinations keyed by receiver name."
  type = map(object({
    country_code = string
    phone_number = string
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for r in var.sms_receivers : can(regex("^[0-9]{1,3}$", r.country_code)) && can(regex("^[0-9]{4,15}$", r.phone_number))])
    error_message = "Invalid sms destination."
  }
}

variable "arm_role_receivers" {
  description = "Arm role destinations keyed by receiver name."
  type = map(object({
    role_id = string
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for r in var.arm_role_receivers : can(regex("(?i)^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", r.role_id))])
    error_message = "Invalid arm role destination."
  }
}

variable "logic_app_receivers" {
  description = "Logic app destinations keyed by receiver name."
  type = map(object({
    resource_id  = string
    callback_url = string
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for r in var.logic_app_receivers : startswith(r.callback_url, "https://") && startswith(lower(r.resource_id), "/subscriptions/")])
    error_message = "Invalid logic app destination."
  }
}

variable "azure_function_receivers" {
  description = "Azure function destinations keyed by receiver name."
  type = map(object({
    function_app_resource_id = string
    function_name            = string
    http_trigger_url         = string
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for r in var.azure_function_receivers : startswith(r.http_trigger_url, "https://") && trimspace(r.function_name) != "" && startswith(lower(r.function_app_resource_id), "/subscriptions/")])
    error_message = "Invalid azure function destination."
  }
}

variable "event_hub_receivers" {
  description = "Event hub destinations keyed by receiver name."
  type = map(object({
    event_hub_namespace = string
    event_hub_name      = string
    subscription_id     = optional(string)
    tenant_id           = optional(string)
  }))
  default  = {}
  nullable = false
  validation {
    condition     = alltrue([for r in var.event_hub_receivers : trimspace(r.event_hub_name) != "" && trimspace(r.event_hub_namespace) != ""])
    error_message = "Invalid event hub destination."
  }
}

variable "webhook_auth" {
  description = "Entra authentication for selected webhook receivers, keyed by webhook name."
  type        = map(object({ object_id = string, identifier_uri = optional(string), tenant_id = optional(string) }))
  default     = {}
  nullable    = false
  validation {
    condition     = alltrue([for name, auth in var.webhook_auth : contains(keys(var.webhook_receivers), name) && can(regex("(?i)^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", auth.object_id))])
    error_message = "Specify an existing webhook name and application object GUID."
  }
}

variable "receiver_schema" {
  description = "Common alert schema overrides by receiver name, excluding SMS."
  type        = map(bool)
  default     = {}
  nullable    = false
  validation {
    condition     = alltrue([for key in keys(var.receiver_schema) : contains(local.receiver_names, key) && !contains(keys(var.sms_receivers), key)])
    error_message = "Schema overrides must target existing receivers that support the common schema."
  }
}
