# SKELETON: not implemented (only one module is implemented in full).
# Planned resources:
#
# Entra ID
# resource "azuread_application" "orders_api"                  # the API: exposes scope Orders.ReadWrite (users) and app role Orders.Partner (partners)
# resource "azuread_service_principal" "orders_api"            # the API's identity in the tenant
#
# API Management
# resource "azurerm_api_management" "this"                     # the gateway; reaches the private AKS ingress through the VNet
# resource "azurerm_api_management_logger" "this"              # gateway logs -> Log Analytics / App Insights
# resource "azurerm_api_management_api_version_set" "orders"   # versioning scheme: URL segment (/orders/v1, /orders/v2)
# resource "azurerm_api_management_api" "orders_v1"            # the v1 API, backend = var.backend_url
# resource "azurerm_api_management_api_policy" "orders_v1"     # validate-jwt (issuer, audience) + rate-limit-by-key per partner client ID