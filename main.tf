module "perimeter" {
  source = "./modules/perimeter_vpc"
  region = var.region
}

module "devops" {
  source = "./modules/devops_vpc"
  region            = var.region
  devops_ami        = var.devops_ami
  perimeter_tgw_id  = module.perimeter.tgw_id
}
