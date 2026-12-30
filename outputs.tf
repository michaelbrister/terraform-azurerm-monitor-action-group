output "id" {
  description = "Azure Monitor action group id."
  value       = azurerm_monitor_action_group.this.id
}

output "name" {
  description = "Azure Monitor action group name."
  value       = azurerm_monitor_action_group.this.name
}

output "short_name" {
  description = "Short name."
  value       = azurerm_monitor_action_group.this.short_name
}

output "receiver_names" {
  description = "Receiver names."
  value       = toset(local.receiver_names)
}
