# ---------------------------------------------------------------------------
# Existing infrastructure (from the brief): read, never created here
# ---------------------------------------------------------------------------

data "azurerm_kubernetes_cluster" "this" {
  name                = var.aks_cluster_name
  resource_group_name = var.aks_resource_group_name
}

data "azurerm_subnet" "private_endpoints" {
  name                 = var.private_endpoint_subnet_name
  virtual_network_name = var.vnet_name
  resource_group_name  = var.vnet_resource_group_name
}

# ---------------------------------------------------------------------------
# Values shared by everything in this environment
# ---------------------------------------------------------------------------

locals {
  service  = "orders-api"
  location = data.azurerm_kubernetes_cluster.this.location # same region as the pods

  # Kubernetes identity of the app: the same in every environment
  kubernetes_namespace = "orders-api"
  service_account_name = "orders-api"

  # Env tags last: merge() lets later maps win, so tfvars can't override these
  tags = merge(var.tags, {
    service     = local.service
    environment = var.environment
    managed_by  = "terraform"
  })
}

# One resource group for everything this service owns in this environment
resource "azurerm_resource_group" "this" {
  name     = "rg-${local.service}-${var.environment}"
  location = local.location
  tags     = local.tags
}

# ---------------------------------------------------------------------------
# Modules: pinned to version tags. Promote a module change by bumping its ref: dev, then QA, then prod.
# ---------------------------------------------------------------------------

module "secrets_config" {
  source = "git::https://github.com/eva-bender/orders-api-infra.git//modules/secrets-config?ref=secrets-config/v1.0.0"

  environment         = var.environment
  location            = local.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags

  tenant_id                  = var.tenant_id
  aks_oidc_issuer_url        = data.azurerm_kubernetes_cluster.this.oidc_issuer_url
  kubernetes_namespace       = local.kubernetes_namespace
  service_account_name       = local.service_account_name
  private_endpoint_subnet_id = data.azurerm_subnet.private_endpoints.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  key_vault_private_dns_zone_id         = var.key_vault_private_dns_zone_id
  app_configuration_private_dns_zone_id = var.app_configuration_private_dns_zone_id
  secrets_officer_principal_ids         = var.secrets_officer_principal_ids
  config_writer_principal_ids           = var.config_writer_principal_ids
}

module "apim" {
  source = "git::https://github.com/eva-bender/orders-api-infra.git//modules/apim?ref=apim/v0.1.0"

  environment         = var.environment
  location            = local.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags

  tenant_id                           = var.tenant_id
  sku_name                            = var.apim_sku_name
  publisher_email                     = var.apim_publisher_email
  backend_url                         = var.orders_api_backend_url
  partner_rate_limit_calls_per_minute = var.partner_rate_limit_calls_per_minute
  log_analytics_workspace_id          = var.log_analytics_workspace_id
}

module "storage" {
  source = "git::https://github.com/eva-bender/orders-api-infra.git//modules/storage?ref=storage/v0.1.0"

  environment         = var.environment
  location            = local.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags

  # The app's identity (created in secrets_config) gets blob access: no keys, no SAS secrets
  workload_identity_principal_id = module.secrets_config.workload_identity_principal_id
  private_endpoint_subnet_id     = data.azurerm_subnet.private_endpoints.id
  log_analytics_workspace_id     = var.log_analytics_workspace_id
}

module "monitoring" {
  source = "git::https://github.com/eva-bender/orders-api-infra.git//modules/monitoring?ref=monitoring/v0.1.0"

  environment         = var.environment
  location            = local.location
  resource_group_name = azurerm_resource_group.this.name
  tags                = local.tags

  log_analytics_workspace_id = var.log_analytics_workspace_id
}
