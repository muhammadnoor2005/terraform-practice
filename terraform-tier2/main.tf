# its like calling the function (eg: module "vpc" { ... } ) and passing the parameters to it (eg: environment, vpc_cidr, public_subnet_cidrs, private_subnet_cidrs, azs)
module "vpc" {
  source = "./modules/vpc"
  environment = var.environment
  vpc_cidr = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  azs = var.azs

}

module "compute" {
  source = "./modules/compute"
  environment = var.environment
  vpc_id = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  private_subnet_ids = module.vpc.private_subnet_ids
  instance_type = var.instance_type
  asg_min_size = var.asg_min_size
  asg_max_size = var.asg_max_size
  asg_desired_capacity = var.asg_desired_capacity
}


module "database" {
  source             = "./modules/database"
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  app_sg_id          = module.compute.app_sg_id
  db_instance_class  = var.db_instance_class
  db_username        = var.db_username
  db_password        = var.db_password
}