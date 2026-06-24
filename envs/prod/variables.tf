variable "region" {
  type    = string
  default = "us-east-1"
}

variable "name_prefix" {
  description = "Prefix for resource names."
  type        = string
  default     = "erp"
}

variable "bucket_prefix" {
  description = "Globally-unique prefix for S3 buckets (e.g. your name/handle)."
  type        = string
  # e.g. "eldanielitu-erp"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "db_name" {
  description = "Initial database name shared by both services."
  type        = string
  default     = "inventory_db"
}

variable "image_tag" {
  description = "Container image tag to deploy (push this tag to ECR)."
  type        = string
  default     = "latest"
}

variable "instance_type" {
  description = "EC2 instance type for the compute host (x86_64, to match the amd64 images)."
  type        = string
  default     = "t3.small"
}

variable "event_bus_name" {
  type    = string
  default = "erp-events"
}

variable "lambda_zip_path" {
  description = "Path to the built PDF Lambda zip."
  type        = string
  default     = "../../lambda/po_pdf/dist/po_pdf.zip"
}

variable "cors_origins" {
  description = "Comma-separated allowed origins for Purchases (empty = allow any)."
  type        = string
  default     = ""
}

variable "purchases_domain" {
  description = "Custom domain for Purchases (e.g. erp-purchases.eldanielitu.dev). Empty = skip."
  type        = string
  default     = ""
}

variable "inventory_domain" {
  description = "Custom domain for Inventory (e.g. erp-inventory.eldanielitu.dev). Empty = skip."
  type        = string
  default     = ""
}
