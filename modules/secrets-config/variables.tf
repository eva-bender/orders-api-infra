variable "environment" {
  description = "Environment name (dev, qa, prod)."
  type        = string
}

variable "location" {
  description = "Azure region for the resources in this module."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group the resources in this module are created in."
  type        = string
}

variable "tags" {
  description = "Tags applied to every resource in this module."
  type        = map(string)
  default     = {}
}

variable "log_analytics_workspace_id" {
  description = "Resource ID of the shared Log Analytics workspace."
  type        = string
}

variable "tenant_id" {
  description = "Entra ID tenant ID (Key Vault requires it)."
  type        = string
}

variable "aks_oidc_issuer_url" {
  description = "OIDC issuer URL of the AKS cluster; Entra trusts tokens it signs (Workload Identity)."
  type        = string
}

variable "kubernetes_namespace" {
  description = "Namespace the Orders API runs in."
  type        = string
}

variable "service_account_name" {
  description = "Kubernetes service account the Orders API pods run as."
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet for the Key Vault and App Configuration private endpoints."
  type        = string
}

variable "key_vault_private_dns_zone_id" {
  description = "Resource ID of the privatelink.vaultcore.azure.net private DNS zone."
  type        = string
}

variable "app_configuration_private_dns_zone_id" {
  description = "Resource ID of the privatelink.azconfig.io private DNS zone."
  type        = string
}

variable "secrets_officer_principal_ids" {
  description = "Object IDs (groups or pipelines) allowed to set secret values in Key Vault."
  type        = list(string)
  default     = []
}

variable "config_writer_principal_ids" {
  description = "Object IDs (e.g. the app's config pipeline) allowed to write App Configuration keys."
  type        = list(string)
  default     = []
}