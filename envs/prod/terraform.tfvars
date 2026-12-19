# Prod environment values. Non-secret only: this file is committed.
# All names and IDs are placeholders.

subscription_id = "55555555-5555-5555-5555-555555555555"
tenant_id       = "22222222-2222-2222-2222-222222222222"
environment     = "prod"

aks_cluster_name        = "aks-platform-prod"
aks_resource_group_name = "rg-platform-prod"

vnet_name                    = "vnet-platform-prod"
vnet_resource_group_name     = "rg-network-prod"
private_endpoint_subnet_name = "snet-private-endpoints"

log_analytics_workspace_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/log-platform-shared"

tags = {
  service     = "orders-api"
  owner       = "orders-team"
  cost_center = "placeholder"
}

# APIM
apim_sku_name                       = "Premium_1" # SLA, VNet injection, availability zones
apim_publisher_email                = "platform-team@example.com"
orders_api_backend_url              = "https://orders-api.prod.internal.example.com"
partner_rate_limit_calls_per_minute = 600 # placeholder: set from partner contracts / load tests