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

variable "workload_identity_principal_id" {
  description = "Object ID of the Orders API pod identity; granted blob data access."
  type        = string
}

variable "private_endpoint_subnet_id" {
  description = "Subnet for the blob private endpoint."
  type        = string
}