variable "bucket_name_prefix" {
  description = "Prefix used to generate a globally unique S3 bucket name"
  type        = string
  default     = "terraform-iac-state"
}

variable "dynamodb_table_name" {
  description = "Name of the DynamoDB table used for Terraform state locking"
  type        = string
  default     = "terraform-iac-locks"
}
