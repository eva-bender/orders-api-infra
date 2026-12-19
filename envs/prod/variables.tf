variable "subscription_id" {
  description = "Azure subscription ID for this environment."
  type        = string
}

variable "tenant_id" {
  description = "Entra ID tenant ID."
  type        = string
}

variable "environment" {
  description = "Environment name, used in resource names and tags."
  type        = string

  validation {
    condition     = contains(["dev", "qa", "prod"], var.environment)
    error_message = "environment must be one of: dev, qa, prod."
  }
}

# Existing AKS cluster (looked up with a data source in main.tf)
variable "aks_cluster_name" {
  description = "Name of the existing AKS cluster for this environment."
  type        = string
}

variable "aks_resource_group_name" {
  description = "Resource group of the existing AKS cluster."
  type        = string
}

# Existing network (for the Key Vault private endpoint)
variable "vnet_name" {
  description = "Name of the existing VNet."
  type        = string
}

variable "vnet_resource_group_name" {
  description = "Resource group of the existing VNet."
  type        = string
}

variable "private_endpoint_subnet_name" {
  description = "Existing subnet where private endpoints are placed."
  type        = string
}

# Shared Log Analytics workspace (passed as an ID, see below)
variable "log_analytics_workspace_id" {
  description = "Resource ID of the shared Log Analytics workspace."
  type        = string
}

variable "tags" {
  description = "Extra tags for every resource created in this environment."
  type        = map(string)
  default     = {}
}

variable "apim_sku_name" {
  description = "APIM SKU, e.g. Developer_1 (dev/qa, no SLA) or Premium_1 (prod)."
  type        = string
}

variable "apim_publisher_email" {
  description = "Contact email shown on the APIM developer portal (required by APIM)."
  type        = string
}

variable "orders_api_backend_url" {
  description = "Private URL of the Orders API ingress in AKS that APIM forwards to."
  type        = string
}

variable "partner_rate_limit_calls_per_minute" {
  description = "Per-partner call limit enforced by the APIM policy."
  type        = number
}

# Private DNS zones for private endpoints (central, shared by all environments)
variable "key_vault_private_dns_zone_id" {
  description = "Resource ID of the privatelink.vaultcore.azure.net private DNS zone."
  type        = string
}

variable "app_configuration_private_dns_zone_id" {
  description = "Resource ID of the privatelink.azconfig.io private DNS zone."
  type        = string
}

# Who may WRITE secrets and config in this environment (the pod only reads)
variable "secrets_officer_principal_ids" {
  description = "Object IDs allowed to set secret values in this environment's Key Vault."
  type        = list(string)
  default     = []
}

variable "config_writer_principal_ids" {
  description = "Object IDs allowed to write keys in this environment's App Configuration store."
  type        = list(string)
  default     = []
}