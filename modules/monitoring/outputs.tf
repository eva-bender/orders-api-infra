output "application_insights_connection_string" {
  description = "App Insights connection string for the Orders API."
  value       = null # later: azurerm_application_insights.this.connection_string
  sensitive   = true # hidden in plan/apply output (still stored in plaintext in state!)
}