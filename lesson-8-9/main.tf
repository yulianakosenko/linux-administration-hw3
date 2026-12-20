module "vpc" {
  source = "./modules/vpc"

  project_name            = "lesson-8-9"
  vpc_cidr                = "10.0.0.0/16"
  availability_zone_count = 3
}

module "ecr" {
  source = "./modules/ecr"

  repository_name = "lesson-8-9-django"
}

module "eks" {
  source = "./modules/eks"

  cluster_name       = "lesson-8-9-eks"
  cluster_version    = "1.36"
  private_subnet_ids = module.vpc.private_subnet_ids
}
module "rds" {
  source = "./modules/rds"

  name            = "lesson-8-9-db"
  use_aurora      = false
  engine          = "postgres"
  engine_version  = "16.3"
  instance_class  = "db.t3.micro"
  multi_az        = false
  database_name   = "appdb"
  master_username = "dbadmin"
  master_password = var.db_password

  vpc_id              = module.vpc.vpc_id
  subnet_ids          = module.vpc.private_subnet_ids
  allowed_cidr_blocks = [module.vpc.vpc_cidr]

  deletion_protection = false
  skip_final_snapshot = true
}

