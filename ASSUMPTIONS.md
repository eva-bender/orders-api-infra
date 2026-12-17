# Assumptions and design decisions

## Assumptions
Facts I could not verify from the brief. If one is wrong, the design changes as noted.

- Each environment has its own subscription; the Terraform state storage account is reachable from all three, with a separate state file per environment.
- The AKS clusters have the Azure Key Vault Secrets Store CSI driver add-on enabled. If not, it is a one-line change on the cluster, owned by the platform team.
- The existing VNet has a subnet available for private endpoints.
- The database already exists and is owned by another team or module; this repo only stores its connection details in Key Vault.
- CI/CD runs on GitHub Actions and authenticates to Azure with OIDC federation (no stored secrets).

## Design decisions
Deliberate choices, each with the reason.

- One folder per environment instead of Terraform workspaces: separate subscriptions and credentials per environment, and the target environment is visible in the file path and in every PR diff.
- Modules live in this repo and are versioned with per-module git tags (`secrets-config/v1.0.0`); environments pin a version, so module changes are promoted dev -> QA -> prod. In production, modules would live in a shared modules repo or a private registry.
- Key Vault uses the Azure RBAC permission model, not legacy access policies.
- Secret values are never set through Terraform (state stores them in plaintext); Terraform creates the vault and access, values are set out-of-band.
- Per-environment `terraform.tfvars` files are committed because they contain only non-secret values.
