provider "azurerm" {
  features {} # required by azurerm, even when empty

  # Required since azurerm 4.0. Makes the target subscription explicit,
  # so you never deploy into whatever `az login` happened to default to.
  subscription_id = var.subscription_id
}

provider "azuread" {
  tenant_id = var.tenant_id
}