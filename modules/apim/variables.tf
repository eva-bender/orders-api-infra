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
  description = "Entra ID tenant that issues the tokens APIM validates."
  type        = string
}

variable "sku_name" {
  description = "APIM SKU, e.g. Developer_1 (dev/qa) or Premium_1 (prod)."
  type        = string
}

variable "publisher_email" {
  description = "Contact email shown on the APIM developer portal (required by APIM)."
  type        = string
}

variable "backend_url" {
  description = "Private URL of the Orders API ingress in AKS."
  type        = string
}

variable "partner_rate_limit_calls_per_minute" {
  description = "Per-partner call limit enforced by the API policy."
  type        = number
}