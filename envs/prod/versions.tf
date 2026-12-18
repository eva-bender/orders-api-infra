terraform {
  # Terraform CLI version: >= 1.17 and < 2.0 (floor = version tested: 1.17.3)
  required_version = "~> 1.17"

  required_providers {
    # Azure resources (Key Vault, identities, APIM, role assignments)
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16" # >= 5.16, < 6.0; exact build pinned in .terraform.lock.hcl
    }
    # Entra ID objects (app registrations), used by the apim module
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.10" # >= 3.10, < 4.0
    }
  }

  # Empty on purpose: backend blocks can't use variables, so per-env values
  # come from backend.hcl at init time (terraform init -backend-config=backend.hcl)
  backend "azurerm" {}
}