output "endpoint" {
  description = "Standard RDS endpoint or Aurora writer/cluster endpoint."
  value       = var.use_aurora ? aws_rds_cluster.this[0].endpoint : aws_db_instance.this[0].address
}
output "reader_endpoint" {
  description = "Aurora reader endpoint; null for standard RDS."
  value       = var.use_aurora ? aws_rds_cluster.this[0].reader_endpoint : null
}
output "port" {
  description = "Database listener port."
  value       = local.db_port
}
output "database_name" {
  description = "Initial database name."
  value       = var.database_name
}
output "security_group_id" {
  description = "Database security group ID."
  value       = aws_security_group.this.id
}
output "subnet_group_name" {
  description = "DB subnet group name."
  value       = aws_db_subnet_group.this.name
}
output "db_instance_id" {
  description = "Standard RDS identifier; null for Aurora."
  value       = var.use_aurora ? null : aws_db_instance.this[0].id
}
output "aurora_cluster_id" {
  description = "Aurora cluster identifier; null for standard RDS."
  value       = var.use_aurora ? aws_rds_cluster.this[0].id : null
}
