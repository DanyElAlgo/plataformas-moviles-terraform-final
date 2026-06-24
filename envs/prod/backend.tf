# Remote state backend (created by infra/bootstrap).
# Backend config cannot use variables — edit `bucket` to match the bootstrap output,
# then run `terraform init`. (region/table/key are pre-filled for the defaults.)
terraform {
  backend "s3" {
    bucket         = "eldanielitu-erp-tfstate"
    key            = "erp/prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "erp-terraform-locks"
    encrypt        = true
  }
}
