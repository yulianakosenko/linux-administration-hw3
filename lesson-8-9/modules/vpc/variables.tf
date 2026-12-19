
variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "project_name" {
  description = "Project name used for resource naming"
  type        = string
}

variable "availability_zone_count" {
  description = "Number of Availability Zones"
  type        = number
  default     = 3

  validation {
    condition     = var.availability_zone_count == 3
    error_message = "Exactly 3 Availability Zones are required."
  }
}
