variable "name_prefix" {
  description = "Prefix for resource names/tags."
  type        = string
}

variable "region" {
  description = "AWS region."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  description = "Number of AZs (and public/private subnet pairs)."
  type        = number
  default     = 2
}

variable "enable_nat" {
  description = "Create a NAT Gateway for private egress. Off by default (compute runs in a public subnet)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags."
  type        = map(string)
  default     = {}
}
