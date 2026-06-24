output "db_endpoint" {
  value = aws_db_instance.this.address
}

output "db_name" {
  value = var.db_name
}

output "connection_secret_arn" {
  description = "Secrets Manager ARN holding the Npgsql connection string."
  # Reference the *version* resource so consumers (the EC2 user_data) wait until the
  # secret value (AWSCURRENT) actually exists, not just the empty secret container.
  value = aws_secretsmanager_secret_version.conn.arn
}
