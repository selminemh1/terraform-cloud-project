locals {
  name_prefix = "${var.project_name}-${var.environment}"
  is_prod     = var.environment == "prod"
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }
}

module "network" {
  source = "../../modules/network"

  name_prefix         = local.name_prefix
  vpc_cidr            = var.vpc_cidr
  azs                 = var.azs
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs
  single_nat_gateway  = var.single_nat_gateway
}
module "security" {
  source = "../../modules/security"

  name_prefix = local.name_prefix
  vpc_id      = module.network.vpc_id
}
module "load_balancer" {
  source                     = "../../modules/load-balancer"
  enable_deletion_protection = local.is_prod
  name_prefix                = local.name_prefix
  vpc_id                     = module.network.vpc_id
  public_subnet_ids          = module.network.public_subnet_ids
  alb_sg_id                  = module.security.alb_sg_id
}
module "compute" {
  source = "../../modules/compute"

  name_prefix           = local.name_prefix
  environment           = var.environment
  instance_type         = var.instance_type
  app_subnet_ids        = module.network.app_subnet_ids
  app_sg_id             = module.security.app_sg_id
  instance_profile_name = module.security.instance_profile_name
  target_group_arn      = module.load_balancer.target_group_arn
  min_size              = var.min_size
  max_size              = var.max_size
  desired_capacity      = var.desired_capacity
  tags                  = local.common_tags
}
module "database" {
  source = "../../modules/database"

  name_prefix             = local.name_prefix
  db_subnet_ids           = module.network.db_subnet_ids
  db_sg_id                = module.security.db_sg_id
  instance_class          = var.db_instance_class
  db_password             = var.db_password
  multi_az                = var.db_multi_az
  deletion_protection     = local.is_prod
  skip_final_snapshot     = !local.is_prod
  backup_retention_period = local.is_prod ? 7 : 1
}

module "storage" {
  source = "../../modules/storage"

  name_prefix = local.name_prefix
  aws_region  = var.aws_region
  tags        = local.common_tags
}