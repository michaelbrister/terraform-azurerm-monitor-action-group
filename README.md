# Azure Monitor action group

Creates one action group with named receivers. An empty group is useful for local tests and has no notification destinations. The common alert schema is enabled by default. Avoid secrets in webhook URLs because Terraform records them in state.

## Example

```hcl
module "on_call" {
  source              = "../../tf-module-azurerm-monitor-action-group"
  workload            = "orders"
  environment         = "prod"
  resource_group_name = "rg-orders-prod"
  short_name          = "orders-prod"
  email_receivers     = { oncall = "oncall@example.com" }
}
```

Replace the example address before applying. The group defaults to global. Set `location` for regional delivery. Use unique receiver names across `email_receivers` and `webhook_receivers`. An omitted `short_name` uses the first 12 characters of the group name. Set a distinct short name for groups with similar prefixes. Pass `module.on_call.id` to a metric alert's `action_group_ids`.

## Receiver configuration

Each input is a map keyed by a unique receiver name. Receiver names must be unique across types, ignoring case.

| Input | Value for each name |
| --- | --- |
| `email_receivers` | Email address |
| `webhook_receivers` | HTTPS URL |
| `sms_receivers` | `country_code` and `phone_number` as digit strings |
| `arm_role_receivers` | `role_id` as a role GUID |
| `logic_app_receivers` | `resource_id`, `callback_url` |
| `azure_function_receivers` | `function_app_resource_id`, `function_name`, `http_trigger_url` |
| `event_hub_receivers` | `event_hub_namespace`, `event_hub_name`, optional subscription and tenant IDs |

For Entra authentication, set `webhook_auth` under the same name as a webhook with `object_id` and optional `identifier_uri` and `tenant_id`. To override `use_common_alert_schema` for a destination, set `receiver_schema = { oncall = false }`. SMS has no schema option. Protect Terraform plans and state when using signed callbacks. Keep addresses, trigger secrets and credentials out of version control.

Additional outputs include `short_name` and `receiver_names`. Set `enable_default_tags = false` to send only caller tags.

## Module behavior

Requires Terraform 1.9+ and AzureRM ~> 4.81. The caller configures the provider. Optional `location_short` and `instance` contribute to the generated name. Set `name_override` to supply an explicit name. Caller tags take precedence over default workload, environment and management tags. Setting `enabled = false` retains the resource. Outputs are `id` and `name`.

## Tests

Run from this directory with Go 1.26+.

```sh
terraform fmt -check -recursive
(cd test && go test -count=1 ./...)
(cd test && TERRATEST_OFFLINE=true go test -count=1 ./...)
```

The full suite validates Terraform and runs mocked provider plans in temporary directories. Offline mode runs provider-free input tests. Neither suite provisions resources.

## Module checks

Run `make docs` after changing the interface. Run `make check` for formatting, validation, TFLint, mocked tests, documentation drift and a Trivy configuration scan. Run `make test-integration` for the provider-backed mock suite. See the CI workflow for tool versions.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 4.81 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 4.81 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_monitor_action_group.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_action_group) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_arm_role_receivers"></a> [arm\_role\_receivers](#input\_arm\_role\_receivers) | Arm role destinations keyed by receiver name. | <pre>map(object({<br/>    role_id = string<br/>  }))</pre> | `{}` | no |
| <a name="input_azure_function_receivers"></a> [azure\_function\_receivers](#input\_azure\_function\_receivers) | Azure function destinations keyed by receiver name. | <pre>map(object({<br/>    function_app_resource_id = string<br/>    function_name            = string<br/>    http_trigger_url         = string<br/>  }))</pre> | `{}` | no |
| <a name="input_email_receivers"></a> [email\_receivers](#input\_email\_receivers) | Email addresses keyed by receiver name. | `map(string)` | `{}` | no |
| <a name="input_enable_default_tags"></a> [enable\_default\_tags](#input\_enable\_default\_tags) | Include workload, environment and management tags. | `bool` | `true` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Enable the resource without changing its Terraform address. | `bool` | `true` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | Environment identifier used in CAF naming and default tags (e.g., dev, test, stg, prod). | `string` | n/a | yes |
| <a name="input_event_hub_receivers"></a> [event\_hub\_receivers](#input\_event\_hub\_receivers) | Event hub destinations keyed by receiver name. | <pre>map(object({<br/>    event_hub_namespace = string<br/>    event_hub_name      = string<br/>    subscription_id     = optional(string)<br/>    tenant_id           = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_instance"></a> [instance](#input\_instance) | Optional instance suffix for CAF naming when deploying multiple instances (e.g., 001, 01). | `string` | `null` | no |
| <a name="input_location"></a> [location](#input\_location) | Azure region for the action group. | `string` | `"global"` | no |
| <a name="input_location_short"></a> [location\_short](#input\_location\_short) | Optional short Azure region code for CAF naming (e.g., eus, eus2, wus2, weu, neu, uks, cac). Omit to keep names shorter. | `string` | `null` | no |
| <a name="input_logic_app_receivers"></a> [logic\_app\_receivers](#input\_logic\_app\_receivers) | Logic app destinations keyed by receiver name. | <pre>map(object({<br/>    resource_id  = string<br/>    callback_url = string<br/>  }))</pre> | `{}` | no |
| <a name="input_name_override"></a> [name\_override](#input\_name\_override) | Explicit resource name in place of the generated name. | `string` | `null` | no |
| <a name="input_receiver_schema"></a> [receiver\_schema](#input\_receiver\_schema) | Common alert schema overrides by receiver name, excluding SMS. | `map(bool)` | `{}` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group that owns this Azure Monitor resource. | `string` | n/a | yes |
| <a name="input_short_name"></a> [short\_name](#input\_short\_name) | Action group display name used in notifications, up to 12 characters. | `string` | `null` | no |
| <a name="input_sms_receivers"></a> [sms\_receivers](#input\_sms\_receivers) | Sms destinations keyed by receiver name. | <pre>map(object({<br/>    country_code = string<br/>    phone_number = string<br/>  }))</pre> | `{}` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags merged over the workload, environment and Terraform defaults. | `map(string)` | `{}` | no |
| <a name="input_use_common_alert_schema"></a> [use\_common\_alert\_schema](#input\_use\_common\_alert\_schema) | Use Azure Monitor's common payload for all receivers. | `bool` | `true` | no |
| <a name="input_webhook_auth"></a> [webhook\_auth](#input\_webhook\_auth) | Entra authentication for selected webhook receivers, keyed by webhook name. | `map(object({ object_id = string, identifier_uri = optional(string), tenant_id = optional(string) }))` | `{}` | no |
| <a name="input_webhook_receivers"></a> [webhook\_receivers](#input\_webhook\_receivers) | HTTPS endpoints keyed by receiver name. Keep secrets out of URLs. | `map(string)` | `{}` | no |
| <a name="input_workload"></a> [workload](#input\_workload) | Short workload or application name used in CAF naming (ag-<workload>-<environment>[-region][-instance]). | `string` | n/a | yes |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | Azure Monitor action group id. |
| <a name="output_name"></a> [name](#output\_name) | Azure Monitor action group name. |
| <a name="output_receiver_names"></a> [receiver\_names](#output\_receiver\_names) | Receiver names. |
| <a name="output_short_name"></a> [short\_name](#output\_short\_name) | Short name. |
<!-- END_TF_DOCS -->