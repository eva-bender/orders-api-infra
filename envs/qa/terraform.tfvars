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


# Private DNS zones (central, in the shared subscription; same for all environments)
key_vault_private_dns_zone_id         = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.vaultcore.azure.net"
app_configuration_private_dns_zone_id = "/subscriptions/33333333-3333-3333-3333-333333333333/resourceGroups/rg-dns/providers/Microsoft.Network/privateDnsZones/privatelink.azconfig.io"

# Writers (placeholders): the DevOps group and the dev config pipeline's identity
# qa
secrets_officer_principal_ids = ["aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa"]  # DevOps group
config_writer_principal_ids   = ["cccccccc-cccc-cccc-cccc-cccccccccccc"]  # QA config pipeline only