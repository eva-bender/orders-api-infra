output "blob_endpoint" {
  description = "Blob service endpoint the API uses (through the private endpoint)."
  value       = null # later: azurerm_storage_account.uploads.primary_blob_endpoint
}

output "container_name" {
  description = "Container holding order documents."
  value       = null # later: azurerm_storage_container.order_documents.name
}