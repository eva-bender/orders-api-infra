# Secrets and config. Everything the Orders API pod needs to get its
# config and secrets at runtime: App Configuration (non-secret config + Key Vault references),
# Key Vault (secret values), the pod's managed identity (Workload Identity) and its access.
# The pod's ConfigMap holds only the App Configuration endpoint and the label to load.
#
# SKELETON: implemented in full in v1.0.0 of this module.
# Planned resources:
#
locals {
  # This module serves the Orders API: names are <type>-orders-api-<env>
  name = "orders-api-${var.environment}"
}

# ---------------------------------------------------------------------------
# Key Vault: secret values (DB connection string, partner webhook secret)
# ---------------------------------------------------------------------------

resource "azurerm_key_vault" "this" {
  name                = "kv-${local.name}" # globally unique, 3-24 chars
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  sku_name            = "standard"
  tags                = var.tags

  rbac_authorization_enabled    = true  # access via Azure RBAC roles, not legacy access policies
  purge_protection_enabled      = true  # deleted vaults/secrets can't be purged early: protects against malicious or accidental loss
  soft_delete_retention_days    = 90    # deleted secrets are recoverable for 90 days
  public_network_access_enabled = false # reachable only through the private endpoint

  network_acls {
    default_action = "Deny"
    bypass         = "None" # no exception for "trusted Azure services"
  }
}

# Private IP for the vault inside the VNet, registered in the central privatelink DNS zone
resource "azurerm_private_endpoint" "key_vault" {
  name                = "pe-kv-${local.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-kv-${local.name}"
    private_connection_resource_id = azurerm_key_vault.this.id
    subresource_names              = ["vault"] # which part of the resource to connect to
    is_manual_connection           = false     # same tenant: approved automatically
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [var.key_vault_private_dns_zone_id]
  }
}

# ---------------------------------------------------------------------------
# App Configuration: non-secret config + Key Vault references
# ---------------------------------------------------------------------------

resource "azurerm_app_configuration" "this" {
  name                = "appcs-${local.name}" # globally unique
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "standard" # free tier has no private endpoints and no SLA
  tags                = var.tags

  local_auth_enabled         = false      # no access keys / connection strings: Entra ID + RBAC only
  public_network_access      = "Disabled" # reachable only through the private endpoint
  purge_protection_enabled   = true       # deleted stores can't be purged early
  soft_delete_retention_days = 7          # deleted stores are recoverable for 7 days (the maximum)
}

# Private IP for the store inside the VNet, registered in the central privatelink DNS zone
resource "azurerm_private_endpoint" "app_configuration" {
  name                = "pe-appcs-${local.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-appcs-${local.name}"
    private_connection_resource_id = azurerm_app_configuration.this.id
    subresource_names              = ["configurationStores"]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [var.app_configuration_private_dns_zone_id]
  }
}

# ---------------------------------------------------------------------------
# Workload Identity: the Orders API pod's Azure identity, trusted via the AKS OIDC issuer
# ---------------------------------------------------------------------------

resource "azurerm_user_assigned_identity" "workload" {
  name                = "id-${local.name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Entra trusts tokens the AKS cluster issues for this one service account
resource "azurerm_federated_identity_credential" "workload" {
  name                      = "fic-aks-${var.kubernetes_namespace}-${var.service_account_name}"
  user_assigned_identity_id = azurerm_user_assigned_identity.workload.id
  issuer                    = var.aks_oidc_issuer_url                                                         # who signs the token: this AKS cluster
  subject                   = "system:serviceaccount:${var.kubernetes_namespace}:${var.service_account_name}" # for whom: orders/orders-api
  audience                  = ["api://AzureADTokenExchange"]                                                  # what the token is for: exchange at Entra
}

# ---------------------------------------------------------------------------
# Access: the pod reads, named writers write. Nobody else has data access.
# ---------------------------------------------------------------------------

# Pod: read config keys
resource "azurerm_role_assignment" "workload_app_config_reader" {
  scope                = azurerm_app_configuration.this.id
  role_definition_name = "App Configuration Data Reader"
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
  principal_type       = "ServicePrincipal" # managed identities are service principals; avoids a lookup race right after creation
}

# Pod: read secret values (the SDK resolves Key Vault references itself)
resource "azurerm_role_assignment" "workload_secrets_user" {
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_user_assigned_identity.workload.principal_id
  principal_type       = "ServicePrincipal"
}

# Writers: set secret values (one role assignment per principal ID)
resource "azurerm_role_assignment" "secrets_officers" {
  for_each = toset(var.secrets_officer_principal_ids)

  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Secrets Officer"
  principal_id         = each.value
}

# Writers: write config keys (the config pipeline; developers too in dev)
resource "azurerm_role_assignment" "config_writers" {
  for_each = toset(var.config_writer_principal_ids)

  scope                = azurerm_app_configuration.this.id
  role_definition_name = "App Configuration Data Owner"
  principal_id         = each.value
}

# ---------------------------------------------------------------------------
# Audit logs: who read or changed which secret / config key -> shared Log Analytics
# ---------------------------------------------------------------------------

resource "azurerm_monitor_diagnostic_setting" "key_vault" {
  name                       = "diag-to-log-analytics"
  target_resource_id         = azurerm_key_vault.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "audit" # every read/write of secrets, with the caller's identity
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

resource "azurerm_monitor_diagnostic_setting" "app_configuration" {
  name                       = "diag-to-log-analytics"
  target_resource_id         = azurerm_app_configuration.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category_group = "audit"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}