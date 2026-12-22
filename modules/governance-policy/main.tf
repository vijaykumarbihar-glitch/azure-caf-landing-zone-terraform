variable "management_group_id" { type = string }
variable "allowed_locations" { type = list(string) }

resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "deny-disallowed-regions"
  display_name         = "Enforce Approved Azure Regions"
  management_group_id  = var.management_group_id
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c"
  parameters = jsonencode({
    listOfAllowedLocations = {
      value = var.allowed_locations
    }
  })
}