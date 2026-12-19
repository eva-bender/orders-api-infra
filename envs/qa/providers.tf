provider "azurerm" {
  features {}

  # Explicit target: never whatever subscription `az login` defaulted to
  subscription_id = var.subscription_id
}

provider "azuread" {
  tenant_id = var.tenant_id
}