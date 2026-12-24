variable "name" {
  description = "Name prefix for database resources."
  type        = string
}
variable "use_aurora" {
  description = "Create Aurora cluster and writer when true; otherwise create one standard RDS instance."
  type        = bool
  default     = false
}
variable "engine" {
  description = "postgres, mysql, aurora-postgresql, or aurora-mysql."
  type        = string
  default     = "postgres"
  validation {
    condition     = contains(["postgres", "mysql", "aurora-postgresql", "aurora-mysql"], var.engine)
    error_message = "Unsupported engine."
  }
}
variable "engine_version" {
  description = "Engine version available in the selected AWS region."
  type        = string
  default     = "16.3"
}
variable "instance_class" {
  description = "RDS instance or Aurora writer instance class."
  type        = string
  default     = "db.t3.micro"
}
variable "multi_az" {
  description = "Enable Multi-AZ for standard RDS; ignored for Aurora."
  type        = bool
  default     = false
}
variable "database_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}
variable "master_username" {
  description = "Master database username."
  type        = string
  default     = "dbadmin"
}
variable "master_password" {
  description = "Master password. Supply via TF_VAR_master_password or a secret manager."
  type        = string
  sensitive   = true
}
variable "port" {
  description = "Optional database port; defaults to 5432 for PostgreSQL or 3306 for MySQL."
  type        = number
  default     = null
}
variable "subnet_ids" {
  description = "Private subnet IDs in at least two Availability Zones."
  type        = list(string)
}
variable "vpc_id" {
  description = "VPC ID for the database security group."
  type        = string
}
variable "allowed_cidr_blocks" {
  description = "CIDR ranges allowed to connect to the database port."
  type        = list(string)
  default     = []
}
variable "allocated_storage" {
  description = "Allocated storage in GiB for standard RDS; ignored for Aurora."
  type        = number
  default     = 20
}
variable "max_allocated_storage" {
  description = "Storage autoscaling maximum for standard RDS; 0 disables autoscaling."
  type        = number
  default     = 100
}
variable "storage_type" {
  description = "Storage type for standard RDS."
  type        = string
  default     = "gp3"
}
variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 7
}
variable "skip_final_snapshot" {
  description = "Skip final snapshot on deletion; use false for production."
  type        = bool
  default     = false
}
variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}
variable "publicly_accessible" {
  description = "Allow public network access; keep false for production."
  type        = bool
  default     = false
}
variable "db_parameter_group_family" {
  description = "Optional explicit DB parameter group family."
  type        = string
  default     = null
}
variable "cluster_parameter_group_family" {
  description = "Optional explicit Aurora cluster parameter group family."
  type        = string
  default     = null
}
variable "tags" {
  description = "Tags applied to created resources."
  type        = map(string)
  default     = {}
}
