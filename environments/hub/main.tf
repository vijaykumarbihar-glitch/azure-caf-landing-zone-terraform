module "management_groups" {
  source = "../../modules/management-groups"

  root_display_name = "${upper(var.org_prefix)} Enterprise Root"
  org_prefix        = var.org_prefix
}

module "hub_spoke" {
  source = "../../modules/hub-spoke-network"

  location          = var.location
  org_prefix        = var.org_prefix
  hub_address_space = var.hub_address_space
  spoke_cidrs       = var.spoke_cidrs
  tags              = var.tags
}

module "governance" {
  source = "../../modules/governance-policy"

  management_group_id = module.management_groups.landing_zones_mg_id
  allowed_locations   = ["centralindia", "southindia"]
}