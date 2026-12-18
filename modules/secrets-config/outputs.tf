output "app_configuration_endpoint" {
  description = "App Configuration endpoint, delivered to the pod via its ConfigMap."
  value       = null # later: azurerm_app_configuration.this.endpoint
}

output "key_vault_uri" {
  description = "Key Vault URI, used to build Key Vault references in App Configuration."
  value       = null # later: azurerm_key_vault.this.vault_uri
}

output "key_vault_name" {
  description = "Key Vault name, for operators setting secret values."
  value       = null # later: azurerm_key_vault.this.name
}

output "workload_identity_client_id" {
  description = "Client ID for the Kubernetes service account annotation azure.workload.identity/client-id."
  value       = null # later: azurerm_user_assigned_identity.workload.client_id
}

output "workload_identity_principal_id" {
  description = "Object ID of the pod identity, for role assignments in other modules (e.g. storage)."
  value       = null # later: azurerm_user_assigned_identity.workload.principal_id
}