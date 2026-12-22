variable "root_display_name" { type = string }
variable "org_prefix" { type = string }

resource "azurerm_management_group" "root" {
  name         = "${var.org_prefix}-root"
  display_name = var.root_display_name
}

resource "azurerm_management_group" "platform" {
  name                       = "${var.org_prefix}-platform"
  display_name               = "Platform"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "landing_zones" {
  name                       = "${var.org_prefix}-landing-zones"
  display_name               = "Landing Zones"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "sandbox" {
  name                       = "${var.org_prefix}-sandbox"
  display_name               = "Sandbox"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "decommissioned" {
  name                       = "${var.org_prefix}-decommissioned"
  display_name               = "Decommissioned"
  parent_management_group_id = azurerm_management_group.root.id
}

output "landing_zones_mg_id" {
  value = azurerm_management_group.landing_zones.id
}