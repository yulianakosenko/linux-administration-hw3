data "aws_vpc" "this" {
  id = var.vpc_id
}
locals {
  aurora_engine = (
    var.engine == "postgres" || var.engine == "aurora-postgresql" ? "aurora-postgresql" :
    var.engine == "mysql" || var.engine == "aurora-mysql" ? "aurora-mysql" : var.engine
  )
  standard_engine = (
    var.engine == "aurora-postgresql" ? "postgres" :
    var.engine == "aurora-mysql" ? "mysql" : var.engine
  )
  version_parts        = split(".", var.engine_version)
  major_version        = local.version_parts[0]
  mysql_family_version = join(".", slice(local.version_parts, 0, min(2, length(local.version_parts))))
  db_parameter_family = coalesce(
    var.db_parameter_group_family,
    local.standard_engine == "postgres" ? "postgres${local.major_version}" : "mysql${local.mysql_family_version}"
  )
  aurora_parameter_family = coalesce(
    var.cluster_parameter_group_family,
    local.aurora_engine == "aurora-postgresql" ? "aurora-postgresql${local.major_version}" : "aurora-mysql${local.mysql_family_version}"
  )
  db_port       = var.port != null ? var.port : (local.standard_engine == "postgres" ? 5432 : 3306)
  common_tags   = merge(var.tags, { ManagedBy = "Terraform", Module = "rds" })
  allowed_cidrs = length(var.allowed_cidr_blocks) > 0 ? var.allowed_cidr_blocks : [data.aws_vpc.this.cidr_block]
}

resource "aws_db_subnet_group" "this" {
  name        = "${var.name}-subnet-group"
  description = "Private subnets for ${var.name}"
  subnet_ids  = var.subnet_ids
  tags        = local.common_tags
}

resource "aws_security_group" "this" {
  name        = "${var.name}-db"
  description = "Database access for ${var.name}"
  vpc_id      = var.vpc_id


  dynamic "ingress" {
    for_each = length(local.allowed_cidrs) > 0 ? [1] : []
    content {
      description = "Database traffic"
      from_port   = local.db_port
      to_port     = local.db_port
      protocol    = "tcp"
      cidr_blocks = local.allowed_cidrs
    }
  }


  egress {
    description = "Outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = local.common_tags
}
