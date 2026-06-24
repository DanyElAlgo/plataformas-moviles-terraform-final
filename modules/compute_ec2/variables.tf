variable "name_prefix" {
  type = string
}

variable "region" {
  type = string
}

variable "subnet_id" {
  description = "Public subnet to launch the instance in."
  type        = string
}

variable "security_group_id" {
  description = "Web SG (80/443 ingress)."
  type        = string
}

variable "instance_type" {
  type    = string
  default = "t3.small"
}

variable "registry" {
  description = "ECR registry host (<account>.dkr.ecr.<region>.amazonaws.com)."
  type        = string
}

variable "purchases_image" {
  description = "Full Purchases image reference (repo_url:tag)."
  type        = string
}

variable "inventory_image" {
  description = "Full Inventory image reference (repo_url:tag)."
  type        = string
}

variable "event_bus_name" {
  type = string
}

variable "event_bus_arn" {
  description = "EventBridge bus ARN (for the events:PutEvents grant)."
  type        = string
}

variable "secret_arn" {
  description = "Secrets Manager ARN holding the DB connection string."
  type        = string
}

variable "domain_purchases" {
  type = string
}

variable "domain_inventory" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
