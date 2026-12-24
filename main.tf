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

  name                    = "lesson-8-9-postgres"
  use_aurora              = false
  engine                  = "postgres"
  engine_version          = "16.16"
  instance_class          = "db.t3.micro"
  database_name           = "django_db"
  master_username         = "dbadmin"
  master_password         = var.db_master_password
  subnet_ids              = module.vpc.private_subnet_ids
  vpc_id                  = module.vpc.vpc_id
  allowed_cidr_blocks     = var.db_allowed_cidr_blocks
  allocated_storage       = 20
  max_allocated_storage   = 100
  backup_retention_period = 0
  publicly_accessible     = false
  deletion_protection     = true
  skip_final_snapshot     = false

  tags = {
    Project = "lesson-8-9"
    Service = "django"
  }
}
