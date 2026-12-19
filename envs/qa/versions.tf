terraform {
  required_version = "~> 1.17"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.16"
    }
    # Used by the apim module (app registrations)
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 3.10"
    }
  }

  # Empty on purpose: backend blocks can't use variables, so per-env values
  # come from backend.hcl at init time (terraform init -backend-config=backend.hcl)
  backend "azurerm" {}
}