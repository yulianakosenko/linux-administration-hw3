terraform {
  backend "s3" {
    bucket         = "terraform-iac-state-09143383"
    key            = "lesson-8-9/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "terraform-iac-locks"
    use_lockfile   = true
  }
}
