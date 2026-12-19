# Dev environment values. Non-secret only: this file is committed.
# All names and IDs are placeholders.

subscription_id = "11111111-1111-1111-1111-111111111111"
tenant_id       = "22222222-2222-2222-2222-222222222222"
environment     = "dev"

aks_cluster_name        = "aks-platform-dev"
aks_resource_group_name = "rg-platform-dev"

vnet_name                    = "vnet-platform-dev"
vnet_resource_group_name     = "rg-network-dev"
private_endpoint_subnet_name = "snet-private-endpoints"

log_analytics_workspace_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-monitoring/providers/Microsoft.OperationalInsights/workspaces/log-platform-shared"

tags = {
  service     = "orders-api"
  owner       = "orders-team"
  cost_center = "placeholder"
}

# APIM
apim_sku_name                       = "Developer_1"
apim_publisher_email                = "platform-team@example.com"
orders_api_backend_url              = "https://orders-api.dev.internal.example.com"
partner_rate_limit_calls_per_minute = 100

# Private DNS zones (central, in the shared subscription; same for all environments)
key_vault_private_dns_zone_id         = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
app_configuration_private_dns_zone_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.azconfig.io"

# Writers (placeholders): the DevOps group and the dev config pipeline's identity
secrets_officer_principal_ids = ["aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"]  # DevOps group
config_writer_principal_ids = [
  "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb", # dev config pipeline
  "ffffffff-ffff-ffff-ffff-ffffffffffff", # developers group (direct edits allowed in dev only)
]