
variable "aws_region" {
  description = "AWS region for infrastructure deployment"
  type        = string
  default     = "eu-central-1"
}

variable "project_name" {
  description = "Project name used for resource naming and tags"
  type        = string
  default     = "terraform-iac"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "availability_zone_count" {
  description = "Number of availability zones"
  type        = number
  default     = 3

  validation {
    condition     = var.availability_zone_count == 3
    error_message = "This assignment requires exactly 3 availability zones."
  }
}

variable "ecr_repository_name" {
  description = "Name of the ECR repository"
  type        = string
  default     = "terraform-iac-app"
}
