variable "db_master_password" {
  description = "Master password for the PostgreSQL RDS instance. Supply via TF_VAR_db_master_password."
  type        = string
  sensitive   = true
}

variable "db_allowed_cidr_blocks" {
  description = "Private VPC CIDR ranges permitted to connect to RDS."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}
