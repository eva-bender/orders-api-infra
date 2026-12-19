output "gateway_url" {
  description = "Public URL of the APIM gateway; clients call <gateway_url>/orders/v1."
  value       = null # later: azurerm_api_management.this.gateway_url
}

output "api_audience" {
  description = "Application ID URI of the API: the audience clients request tokens for."
  value       = null # later: one(azuread_application.orders_api.identifier_uris)
}