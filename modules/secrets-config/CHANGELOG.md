# Changelog

## 1.0.0

- Full implementation: Key Vault and App Configuration (private endpoints, public access off, local auth off, purge protection), the pod's managed identity with a federated credential for AKS Workload Identity, role assignments (pod read-only, named writers), and audit logs to Log Analytics.
- Breaking: new required inputs `key_vault_private_dns_zone_id` and `app_configuration_private_dns_zone_id`.

## 0.1.0

- Skeleton: inputs, outputs and planned resources.