# Secrets and config. Everything the Orders API pod needs to get its
# config and secrets at runtime: App Configuration (non-secret config + Key Vault references),
# Key Vault (secret values), the pod's managed identity (Workload Identity) and its access.
# The pod's ConfigMap holds only the App Configuration endpoint and the label to load.
#
# SKELETON: implemented in full in v1.0.0 of this module.
# Planned resources:
#
# resource "azurerm_key_vault" "this"                                  # RBAC mode, purge protection, public access off
# resource "azurerm_private_endpoint" "key_vault"                      # private IP in the VNet for the vault
# resource "azurerm_app_configuration" "this"                          # one store per env; local auth (access keys) off, public access off
# resource "azurerm_private_endpoint" "app_configuration"              # private IP in the VNet for the store
# resource "azurerm_user_assigned_identity" "workload"                 # the Orders API pod's identity
# resource "azurerm_federated_identity_credential" "workload"          # trust: AKS OIDC issuer + system:serviceaccount:<ns>:<sa>
# resource "azurerm_role_assignment" "workload_app_config_reader"      # pod identity: App Configuration Data Reader
# resource "azurerm_role_assignment" "workload_secrets_user"           # pod identity: Key Vault Secrets User (the SDK resolves KV references)
# resource "azurerm_monitor_diagnostic_setting" "key_vault"            # audit logs (who read which secret) -> Log Analytics
# resource "azurerm_monitor_diagnostic_setting" "app_configuration"    # audit logs -> Log Analytics