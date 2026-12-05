
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project   = "terraform-iac"
      ManagedBy = "Terraform"
      Purpose   = "Terraform State Backend"
    }
  }
}
