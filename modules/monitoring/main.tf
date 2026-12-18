# SKELETON: not implemented. App-level telemetry for the Orders API.
# Planned resources:
#
# resource "azurerm_application_insights" "this"                            # workspace-based, on the shared Log Analytics workspace
# resource "azurerm_monitor_action_group" "orders_team"                     # who gets alerted
# resource "azurerm_monitor_scheduled_query_rules_alert_v2" "server_errors" # alert on 5xx error rate