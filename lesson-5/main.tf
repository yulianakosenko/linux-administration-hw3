
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr                = var.vpc_cidr
  project_name            = var.project_name
  availability_zone_count = var.availability_zone_count
}

module "ecr" {
  source = "./modules/ecr"

  repository_name      = var.ecr_repository_name
  image_tag_mutability = "IMMUTABLE"
}
