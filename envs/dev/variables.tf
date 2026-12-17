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