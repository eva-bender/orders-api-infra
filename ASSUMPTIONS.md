# Assumptions and design decisions

## Assumptions
Facts I could not verify from the brief. If one is wrong, the design changes as noted.

- Each environment has its own subscription; the Terraform state storage account is reachable from all three, with a separate state file per environment.
- The AKS clusters have the Azure Key Vault Secrets Store CSI driver add-on enabled. If not, it is a one-line change on the cluster, owned by the platform team.
- The existing VNet has a subnet available for private endpoints.
- The database already exists and is owned by another team or module; this repo only stores its connection details in Key Vault.
- CI/CD runs on GitHub Actions and authenticates to Azure with OIDC federation (no stored secrets).
- The existing Terraform state storage account is shared by all environments (the brief lists one); it has shared-key access disabled and blob versioning + soft delete enabled, so state can be recovered.
- Shared resources (Log Analytics workspace, ACR) may live in a separate shared subscription, so they are referenced by resource ID instead of looked up with a data source. Per-environment resources (AKS, VNet) are looked up by name..
- New resources are created in the same region as the environment's AKS cluster (read from the cluster, not configured separately).


## Design decisions
Deliberate choices, each with the reason.

- One folder per environment instead of Terraform workspaces: separate subscriptions and credentials per environment, and the target environment is visible in the file path and in every PR diff.
- Modules live in this repo and are versioned with per-module git tags (`secrets-config/v1.0.0`); environments pin a version, so module changes are promoted dev -> QA -> prod. In production, modules would live in a shared modules repo or a private registry.
- Key Vault uses the Azure RBAC permission model, not legacy access policies.
- Secret values are never set through Terraform (state stores them in plaintext); Terraform creates the vault and access, values are set out-of-band.
- Per-environment `terraform.tfvars` files are committed because they contain only non-secret values.
- Skeleton modules are valid Terraform: real inputs and outputs (`value = null` placeholders), with planned resources listed as comments, so `terraform validate` passes for the whole repo. I read "files in the skeleton can contain only resource names, inputs, outputs and comments" as the minimum for skeleton modules, not a ban on environment wiring (versions, backend, tfvars), which the brief asks for.
- `.terraform.lock.hcl` is committed per environment, with hashes for Windows, Linux and macOS: every machine and CI runner uses the same verified provider build, and CI runs `init -lockfile=readonly`.
- Version floors are the versions tested (Terraform 1.17, azurerm 5.16, azuread 3.10); modules require only minimums (`>=`), environments pin with `~>`.
- State isolation: one container per environment (`tfstate-dev`, `tfstate-qa`, `tfstate-prod`) with Entra ID auth (`use_azuread_auth`) and RBAC at container scope, so only prod CI and a few admins can read prod state. Starting from scratch, I would use a separate state account in each environment's subscription for a hard isolation boundary; I used the existing shared account as given.