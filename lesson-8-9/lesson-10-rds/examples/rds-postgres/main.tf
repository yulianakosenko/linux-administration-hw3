terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
}
provider "aws" {
  region = var.aws_region
}

variable "aws_region" {
  type    = string
  default = "eu-central-1"
}
variable "vpc_id" {
  type = string
}
variable "private_subnet_ids" {
  type = list(string)
}
variable "db_password" {
  type      = string
  sensitive = true
}

module "rds" {
  source              = "../../../modules/rds"
  name                = "lesson-db-postgres"
  use_aurora          = false
  engine              = "postgres"
  engine_version      = "16.3"
  instance_class      = "db.t3.micro"
  multi_az            = false
  database_name       = "appdb"
  master_username     = "dbadmin"
  master_password     = var.db_password
  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
  deletion_protection = false
  skip_final_snapshot = true
}
output "db_endpoint" {
  value = module.rds.endpoint
}
