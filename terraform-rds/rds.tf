# ── DB Subnet Group ──────────────────────────────────────────────────────────
# RDS needs to know which subnets it can use (must span at least 2 AZs).

resource "aws_db_subnet_group" "main" {
  name        = "${var.project}-rds-subnet-group"
  subnet_ids  = data.aws_subnets.default.ids
  description = "Default VPC subnets for ${var.project} RDS"

  tags = {
    Name      = "${var.project}-rds-subnet-group"
    ManagedBy = "terraform"
  }
}

# ── RDS Parameter Group ───────────────────────────────────────────────────────
# Allows customising PostgreSQL settings without recreating the instance.

resource "aws_db_parameter_group" "postgres" {
  name        = "${var.project}-postgres${var.postgres_version}-params"
  family      = "postgres${var.postgres_version}"
  description = "Custom parameter group for ${var.project} PostgreSQL ${var.postgres_version}"

  # Example: force SSL connections
  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }

  tags = {
    Name      = "${var.project}-postgres-params"
    ManagedBy = "terraform"
  }
}

# ── RDS Instance ──────────────────────────────────────────────────────────────

resource "aws_db_instance" "postgres" {
  identifier = "${var.project}-postgres"

  # Engine
  engine         = "postgres"
  engine_version = var.postgres_version
  instance_class = var.db_instance_class

  # Storage
  allocated_storage     = var.db_allocated_storage
  max_allocated_storage = var.db_max_allocated_storage # enables autoscaling
  storage_type          = "gp2"
  storage_encrypted     = true # encrypt at rest using AWS-managed key

  # Database
  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  # Network
  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  publicly_accessible    = false # private — only reachable inside the VPC

  # Parameter group
  parameter_group_name = aws_db_parameter_group.postgres.name

  # Availability
  multi_az = var.multi_az

  # Backups
  backup_retention_period = var.backup_retention_days
  backup_window           = "02:00-03:00" # UTC
  maintenance_window      = "Mon:03:00-Mon:04:00"

  # Snapshots
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.project}-postgres-final-snapshot"
  copy_tags_to_snapshot     = true

  # Upgrades
  auto_minor_version_upgrade = true
  deletion_protection        = false # set true in production

  tags = {
    Name        = "${var.project}-postgres"
    Environment = "training"
    ManagedBy   = "terraform"
  }
}
