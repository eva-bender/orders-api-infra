# Assumptions and design decisions

## Assumptions
Facts I could not verify from the brief. If one is wrong, the design changes as noted.

- Each environment has its own subscription.
- The existing VNet has a subnet available for private endpoints.
- The database already exists and is owned by another team or module; this repo only stores its connection details in Key Vault.
- CI/CD runs on GitHub Actions and authenticates to Azure with OIDC federation (no stored secrets).
- The existing Terraform state storage account is shared by all environments (the brief lists one); it has shared-key access disabled and blob versioning + soft delete enabled, so state can be recovered.
- Shared resources (Log Analytics workspace, ACR) may live in a separate shared subscription, so they are referenced by resource ID instead of looked up with a data source. Per-environment resources (AKS, VNet) are looked up by name.
- New resources are created in the same region as the environment's AKS cluster (read from the cluster, not configured separately).
- We are allowed to create resource groups in each environment's subscription: one per service per environment (`rg-orders-api-<env>`), so the service's resources are managed, locked and access-controlled together. If resource groups are pre-created by the platform team, the environment looks one up with a data source instead.
- The Orders API runs in namespace `orders-api` as service account `orders-api`, and is exposed inside the VNet by a private ingress that APIM can reach.
- Private DNS zones for private endpoints (`privatelink.vaultcore.azure.net`, `privatelink.azconfig.io`) already exist centrally and are linked to each environment's VNet; they are passed in by resource ID.
- Any signed-in user of the company tenant may call the API (the brief's wording). If access must be narrower, an `Orders.User` app role is assigned to an Entra group and checked by APIM.
- The frontend that users sign into already has its own app registration, which is granted the API's delegated `Orders.ReadWrite` scope.
- Each partner gets its own app registration in our tenant during onboarding, assigned the `Orders.Partner` app role. Partner credentials (preferably certificates) are issued out-of-band, never through Terraform.
- The database supports Entra ID authentication (Azure SQL and Azure Database for PostgreSQL do), so the target state is the pod's managed identity connecting without a password. Until then, the connection string is a Key Vault secret.
- Pipelines that write to private-only data planes (App Configuration keys) run on self-hosted GitHub runners inside the VNet; GitHub-hosted runners cannot reach private endpoints. Control-plane Terraform (vaults, stores, role assignments) works from either.


## Design decisions
Deliberate choices, each with the reason.

- One folder per environment instead of Terraform workspaces: separate subscriptions and credentials per environment, and the target environment is visible in the file path and in every PR diff.
- Modules live in this repo and are versioned with per-module git tags (`secrets-config/v1.0.0`); environments pin a version, so module changes are promoted dev -> QA -> prod. In production, modules would live in a shared modules repo or a private registry.
- Environments call modules through pinned git tags, e.g. `source = "git::https://github.com/eva-bender/orders-api-infra.git//modules/secrets-config?ref=secrets-config/v1.0.0"`, never local paths or branches: a module change reaches an environment only when its ref is bumped, so it is promoted dev -> QA -> prod one PR at a time, and a rollback is reverting the ref. `terraform init` therefore needs read access to this repository.
- Key Vault uses the Azure RBAC permission model, not legacy access policies.
- Secret values are never set through Terraform (state stores them in plaintext); Terraform creates the vault and access, values are set out-of-band.
- Per-environment `terraform.tfvars` files are committed because they contain only non-secret values.
- Skeleton modules are valid Terraform: real inputs and outputs (`value = null` placeholders), with planned resources listed as comments, so `terraform validate` passes for the whole repo. I read "files in the skeleton can contain only resource names, inputs, outputs and comments" as the minimum for skeleton modules, not a ban on environment wiring (versions, backend, tfvars), which the brief asks for.
- `.terraform.lock.hcl` is committed per environment, with hashes for Windows, Linux and macOS: every machine and CI runner uses the same verified provider build, and CI runs `init -lockfile=readonly`.
- Version floors are the versions tested (Terraform 1.17, azurerm 5.16, azuread 3.10); modules require only minimums (`>=`), environments pin with `~>`.
- Non-secret config lives in Azure App Configuration, one store per environment: App Configuration RBAC is store-level, so a shared store with per-environment labels would let non-prod identities read prod config. Secrets stay in Key Vault and appear in App Configuration only as Key Vault references, which the app's SDK resolves with the pod's Workload Identity. The pod's ConfigMap holds only the App Configuration endpoint and the label to load.
- App Configuration labels track the config schema version (starting at `v1`), not the API version: the label changes only on breaking config changes, so old and new pods can run side by side during a rollout.
- Config keys are managed as code in the app repository (one file per environment, secrets only as Key Vault reference URIs) and imported by the app's pipeline. Terraform creates the stores, the identities and the access, not the keys: config changes more often than infrastructure and belongs to the app team's lifecycle.
- Access to secrets: only the environment's Orders API pod identity can read its secrets (`Key Vault Secrets User`). Writers (`Key Vault Secrets Officer`, a small group per environment) are separate from readers, and no person has standing read access to prod secrets. Every access is audited in Log Analytics.
- Key Vault and App Configuration are private-only in every environment (private endpoints, public access disabled, local auth keys disabled). People reach them over VPN.
- One Kubernetes namespace per app (`orders-api`): anyone who can create pods in a namespace can use any service account in it, so the namespace is the Workload Identity security boundary. Sharing a namespace with other workloads would let them use the API's Azure identity. Each environment has its own cluster, so namespaces carry no environment suffix.
- Users and partners call the same API, told apart by their token: users carry the delegated scope `Orders.ReadWrite` (`scp`), partners the app role `Orders.Partner` (`roles`). APIM validates every token and rate-limits partners per client ID.
- APIM SKU: `Developer_1` in dev and QA (no SLA, low cost), `Premium_1` in prod (SLA, VNet injection to reach the private AKS ingress, zone redundancy). `StandardV2` with VNet integration is the cheaper alternative if zone redundancy is not required.
- The wiring in each environment's `main.tf` (locals and module calls) is duplicated across dev, QA and prod. That is acceptable for three environments; at larger scale, a composition module or Terragrunt would remove it.
- State isolation: one container per environment (`tfstate-dev`, `tfstate-qa`, `tfstate-prod`) with Entra ID auth (`use_azuread_auth`) and RBAC at container scope, so only prod CI and a few admins can read prod state. Starting from scratch, I would use a separate state account in each environment's subscription for a hard isolation boundary; I used the existing shared account as given.