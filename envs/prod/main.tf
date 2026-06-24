locals {
  name_prefix = var.name_prefix
  tags = {
    Project   = "erp-cloud-final"
    ManagedBy = "terraform"
    Env       = "prod"
  }
  registry = split("/", aws_ecr_repository.purchases.repository_url)[0]
}

# --- Container registries (must exist before pushing images) ---
resource "aws_ecr_repository" "purchases" {
  name                 = "${local.name_prefix}-purchases"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = local.tags
}

resource "aws_ecr_repository" "inventory" {
  name                 = "${local.name_prefix}-inventory"
  image_tag_mutability = "MUTABLE"
  force_delete         = true
  image_scanning_configuration {
    scan_on_push = true
  }
  tags = local.tags
}

# --- Networking (NAT off: compute runs in a public subnet) ---
module "network" {
  source      = "../../modules/network"
  name_prefix = local.name_prefix
  region      = var.region
  vpc_cidr    = var.vpc_cidr
  az_count    = 2
  enable_nat  = false
  tags        = local.tags
}

# --- Database ---
module "database" {
  source                 = "../../modules/database"
  name_prefix            = local.name_prefix
  private_subnet_ids     = module.network.private_subnet_ids
  vpc_security_group_ids = [module.network.rds_security_group_id]
  db_name                = var.db_name
  tags                   = local.tags
}

# --- Serverless (Pilar 4): bus + rule + Lambda + S3 + DLQ ---
module "serverless" {
  source              = "../../modules/serverless"
  name_prefix         = local.name_prefix
  event_bus_name      = var.event_bus_name
  reports_bucket_name = "${var.bucket_prefix}-reports"
  lambda_zip_path     = var.lambda_zip_path
  tags                = local.tags
}

# --- Compute: single EC2 host running both containers behind Caddy (HTTPS) ---
module "compute" {
  source            = "../../modules/compute_ec2"
  name_prefix       = local.name_prefix
  region            = var.region
  subnet_id         = module.network.public_subnet_ids[0]
  security_group_id = module.network.web_security_group_id
  instance_type     = var.instance_type

  registry        = local.registry
  purchases_image = "${aws_ecr_repository.purchases.repository_url}:${var.image_tag}"
  inventory_image = "${aws_ecr_repository.inventory.repository_url}:${var.image_tag}"

  event_bus_name = module.serverless.event_bus_name
  event_bus_arn  = module.serverless.event_bus_arn
  secret_arn     = module.database.connection_secret_arn

  domain_purchases = var.purchases_domain
  domain_inventory = var.inventory_domain

  tags = local.tags
}
