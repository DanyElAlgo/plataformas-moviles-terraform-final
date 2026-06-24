variable "name_prefix" {
  type = string
}

variable "event_bus_name" {
  description = "Name of the custom EventBridge bus the API publishes to."
  type        = string
  default     = "erp-events"
}

variable "reports_bucket_name" {
  description = "Globally-unique S3 bucket name for generated PO PDFs."
  type        = string
}

variable "lambda_zip_path" {
  description = "Path to the built Lambda zip (produced by lambda/po_pdf/build.sh)."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
