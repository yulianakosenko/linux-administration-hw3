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

