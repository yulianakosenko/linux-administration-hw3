module "s3_backend" {
  source = "../modules/s3-backend"

  bucket_name_prefix  = "terraform-iac-state"
  dynamodb_table_name = "terraform-iac-locks"
}
