# Existing state storage account (from the brief). Names are placeholders.
subscription_id      = "00000000-0000-0000-0000-000000000000" # subscription holding the state account
resource_group_name  = "rg-tfstate"
storage_account_name = "sttfstateorg"
container_name       = "tfstate-prod"            # one container per environment
key                  = "orders-api.tfstate"     # blob name inside the container
use_azuread_auth     = true                     # Entra ID + RBAC, not storage account keys