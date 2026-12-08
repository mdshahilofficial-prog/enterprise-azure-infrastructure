module "resource_group" {
  source = "../../modules/rg"
  rgs    = var.rgs
}
module "virtual_network" {
  source = "../../modules/vnet"
  vnets  = var.vnets
}