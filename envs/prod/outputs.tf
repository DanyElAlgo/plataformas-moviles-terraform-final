# --- ECR (push images here before launching/redeploying the host) ---
output "ecr_purchases_url" {
  value = aws_ecr_repository.purchases.repository_url
}

output "ecr_inventory_url" {
  value = aws_ecr_repository.inventory.repository_url
}

# --- Compute host: point your A records at this Elastic IP ---
output "compute_public_ip" {
  description = "Crea A records: purchases/inventory subdomains -> esta IP."
  value       = module.compute.public_ip
}

output "compute_instance_id" {
  value = module.compute.instance_id
}

# --- Data / serverless ---
output "db_endpoint" {
  value = module.database.db_endpoint
}

output "reports_bucket" {
  value = module.serverless.reports_bucket
}

output "event_bus_name" {
  value = module.serverless.event_bus_name
}

output "pdf_lambda_name" {
  value = module.serverless.lambda_name
}
