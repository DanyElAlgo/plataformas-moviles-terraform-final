# Database module: a single managed RDS PostgreSQL instance in private subnets,
# with the generated password and the full Npgsql connection string stored in
# AWS Secrets Manager. No secret ever leaves AWS or touches the repo.

resource "random_password" "db" {
  length  = 24
  special = false # keep it URL/connection-string safe
}

resource "aws_db_subnet_group" "this" {
  name       = "${var.name_prefix}-db-subnets"
  subnet_ids = var.private_subnet_ids
  tags       = var.tags
}

resource "aws_db_instance" "this" {
  identifier     = "${var.name_prefix}-pg"
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = var.db_name
  username = var.username
  password = random_password.db.result
  port     = 5432

  db_subnet_group_name   = aws_db_subnet_group.this.name
  vpc_security_group_ids = var.vpc_security_group_ids
  publicly_accessible    = false
  multi_az               = false

  backup_retention_period = var.backup_retention_period
  skip_final_snapshot     = true
  deletion_protection     = false
  apply_immediately       = true

  tags = var.tags
}

# Full connection string the .NET apps read as ConnectionStrings__DefaultConnection.
# RDS forces TLS, so Npgsql needs SSL Mode=Require + Trust Server Certificate.
locals {
  connection_string = join(";", [
    "Host=${aws_db_instance.this.address}",
    "Port=5432",
    "Database=${var.db_name}",
    "Username=${var.username}",
    "Password=${random_password.db.result}",
    "SSL Mode=Require",
    "Trust Server Certificate=true",
  ])
}

resource "aws_secretsmanager_secret" "conn" {
  name        = "${var.name_prefix}/rds/connection-string"
  description = "Npgsql connection string for the ERP database."
  tags        = var.tags
}

resource "aws_secretsmanager_secret_version" "conn" {
  secret_id     = aws_secretsmanager_secret.conn.id
  secret_string = local.connection_string
}
