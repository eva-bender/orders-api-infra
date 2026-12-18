# QA environment values. Non-secret only: this file is committed.
# All names and IDs are placeholders.

subscription_id = "44444444-4444-4444-4444-444444444444"
tenant_id       = "22222222-2222-2222-2222-222222222222"
environment     = "qa"

aks_cluster_name        = "aks-platform-qa"
aks_resource_group_name = "rg-platform-qa"

vnet_name                    = "vnet-platform-qa"
vnet_resource_group_name     = "rg-network-qa"
private_endpoint_subnet_name = "snet-private-endpoints"

log_analytics_workspace_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/log-platform-shared"

tags = {
  service     = "orders-api"
  owner       = "orders-team"
  cost_center = "placeholder"
}

# APIM
apim_sku_name                       = "Developer_1" # no SLA: fine for non-production
apim_publisher_email                = "platform-team@example.com"
orders_api_backend_url              = "https://orders-api.qa.internal.example.com"
partner_rate_limit_calls_per_minute = 100