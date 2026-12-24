terraform {
  backend "s3" {
    bucket         = "terraform-iac-state-09143383"
    key            = "lesson-8-9/cluster-addons/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "terraform-iac-locks"
    use_lockfile   = true
  }
}
