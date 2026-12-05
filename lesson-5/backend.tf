
# Configure this backend after running the bootstrap configuration.
#
# terraform {
#   backend "s3" {
#     bucket         = "REPLACE_WITH_BOOTSTRAP_BUCKET_NAME"
#     key            = "lesson-5/terraform.tfstate"
#     region         = "eu-central-1"
#     encrypt        = true
#     dynamodb_table = "terraform-iac-locks"
#     use_lockfile   = true
#   }
# }
