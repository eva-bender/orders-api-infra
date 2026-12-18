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