resource "aws_rds_cluster_parameter_group" "this" {
  count  = var.use_aurora ? 1 : 0
  name   = "${var.name}-cluster-params"
  family = local.aurora_parameter_family

  parameter {
    name         = "max_connections"
    value        = "100"
    apply_method = "pending-reboot"
  }
  dynamic "parameter" {
    for_each = local.aurora_engine == "aurora-postgresql" ? [1] : []
    content {
      name         = "log_statement"
      value        = "ddl"
      apply_method = "immediate"
    }
  }
  dynamic "parameter" {
    for_each = local.aurora_engine == "aurora-postgresql" ? [1] : []
    content {
      name         = "work_mem"
      value        = "4096"
      apply_method = "immediate"
    }
  }
  tags = local.common_tags
}

resource "aws_db_parameter_group" "aurora_instance" {
  count  = var.use_aurora ? 1 : 0
  name   = "${var.name}-aurora-instance-params"
  family = local.aurora_parameter_family

  parameter {
    name         = "max_connections"
    value        = "100"
    apply_method = "pending-reboot"
  }
  dynamic "parameter" {
    for_each = local.aurora_engine == "aurora-postgresql" ? [1] : []
    content {
      name         = "log_statement"
      value        = "ddl"
      apply_method = "immediate"
    }
  }
  dynamic "parameter" {
    for_each = local.aurora_engine == "aurora-postgresql" ? [1] : []
    content {
      name         = "work_mem"
      value        = "4096"
      apply_method = "immediate"
    }
  }
  tags = local.common_tags
}

resource "aws_rds_cluster" "this" {
  count                           = var.use_aurora ? 1 : 0
  cluster_identifier              = var.name
  engine                          = local.aurora_engine
  engine_version                  = var.engine_version
  database_name                   = var.database_name
  master_username                 = var.master_username
  master_password                 = var.master_password
  port                            = local.db_port
  db_subnet_group_name            = aws_db_subnet_group.this.name
  vpc_security_group_ids          = [aws_security_group.this.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.this[0].name
  backup_retention_period         = var.backup_retention_period
  storage_encrypted               = true
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = var.skip_final_snapshot
  copy_tags_to_snapshot           = true
  tags                            = local.common_tags
}

resource "aws_rds_cluster_instance" "writer" {
  count                      = var.use_aurora ? 1 : 0
  identifier                 = "${var.name}-writer"
  cluster_identifier         = aws_rds_cluster.this[0].id
  engine                     = aws_rds_cluster.this[0].engine
  engine_version             = aws_rds_cluster.this[0].engine_version
  instance_class             = var.instance_class
  db_subnet_group_name       = aws_db_subnet_group.this.name
  db_parameter_group_name    = aws_db_parameter_group.aurora_instance[0].name
  publicly_accessible        = var.publicly_accessible
  auto_minor_version_upgrade = true
  tags                       = local.common_tags
}
