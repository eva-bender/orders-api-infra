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

# Private DNS zones (central, in the shared subscription; same for all environments)
key_vault_private_dns_zone_id         = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
app_configuration_private_dns_zone_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.azconfig.io"

# Writers (placeholders): the DevOps group and the dev config pipeline's identity
# prod
secrets_officer_principal_ids = ["dddddddd-dddd-dddd-dddd-dddddddddddd"]  # prod secret owners (small group)
config_writer_principal_ids   = ["eeeeeeee-eeee-eeee-eeee-eeeeeeeeeeee"]  # prod config pipeline only