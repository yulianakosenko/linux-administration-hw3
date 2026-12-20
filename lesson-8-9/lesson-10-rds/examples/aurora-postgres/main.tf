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
  name                = "lesson-aurora-postgres"
  use_aurora          = true
  engine              = "aurora-postgresql"
  engine_version      = "16.1"
  instance_class      = "db.t3.medium"
  database_name       = "appdb"
  master_username     = "dbadmin"
  master_password     = var.db_password
  vpc_id              = var.vpc_id
  subnet_ids          = var.private_subnet_ids
  allowed_cidr_blocks = ["10.0.0.0/16"]
  deletion_protection = false
  skip_final_snapshot = true
}
output "writer_endpoint" {
  value = module.rds.endpoint
}
output "reader_endpoint" {
  value = module.rds.reader_endpoint
}
