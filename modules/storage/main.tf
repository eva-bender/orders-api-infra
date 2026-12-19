# SKELETON: not implemented. Replaces the requested /app/uploads local folder (see README, Bonus 1).
# Planned resources:
#
# resource "azurerm_storage_account" "uploads"                    # shared keys disabled, public access off, versioning + soft delete
# resource "azurerm_storage_container" "order_documents"          # private container for PDFs and images
# resource "azurerm_private_endpoint" "blob"                      # private IP in the VNet for blob access
# resource "azurerm_role_assignment" "workload_blob_contributor"  # pod identity: Storage Blob Data Contributor, scoped to the container
# resource "azurerm_monitor_diagnostic_setting" "blob"            # access logs -> Log Analytics