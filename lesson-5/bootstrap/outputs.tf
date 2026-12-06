output "state_bucket_name" {
  description = "Name of the S3 bucket used for Terraform state"
  value       = module.s3_backend.state_bucket_name
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB table used for state locking"
  value       = module.s3_backend.dynamodb_table_name
}

output "aws_region" {
  description = "AWS region used for the backend resources"
  value       = var.aws_region
}
