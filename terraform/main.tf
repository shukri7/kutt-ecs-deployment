module "vpc" {
  source     = "./modules/vpc"
  cidr_block = "10.0.0.0/16"
}

module "security_groups" {
  source = "./modules/sg"
  vpc_id = module.vpc.vpc_id
}

module "alb" {
  source            = "./modules/alb"
  alb_sg_id         = module.security_groups.alb_sg_id
  public_subnet_ids = module.vpc.public_subnet_ids
  vpc_id            = module.vpc.vpc_id
  certificate_arn   = "arn:aws:acm:us-east-1:334807430877:certificate/cb69d5a4-7238-413c-b4cb-8cc5d86a68aa"
}

module "rds" {
  source             = "./modules/rds"
  private_subnet_ids = module.vpc.private_subnet_ids
  rds_sg_id          = module.security_groups.rds_sg_id
}

module "ecs" {
  source             = "./modules/ecs"
  db_secret_arn      = module.rds.db_secret_arn
  db_host            = module.rds.db_address
  target_group_arn   = module.alb.target_group_arn
  ecs_sg_id          = module.security_groups.ecs_sg_id
  private_subnet_ids = module.vpc.private_subnet_ids
  depends_on         = [module.alb]
}
