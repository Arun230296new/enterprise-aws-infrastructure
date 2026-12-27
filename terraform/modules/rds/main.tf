resource "random_id" "snapshot" {
  byte_length = 4
}

resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnets"
  subnet_ids = var.database_subnet_ids

  tags = {
    Name    = "${var.project_name}-db-subnets"
    Project = var.project_name
  }
}

resource "aws_db_instance" "main" {
  identifier = "${var.project_name}-mysql"

  engine         = "mysql"
  instance_class = var.instance_class

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "enterprise_app"
  username = var.master_username
  password = var.master_password
  port     = 3306

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [var.database_security_group_id]
  publicly_accessible    = false

  multi_az                   = false
  backup_retention_period    = var.backup_retention_period
  backup_window              = "16:00-17:00"
  maintenance_window         = "sun:17:00-sun:18:00"
  auto_minor_version_upgrade = true
  copy_tags_to_snapshot      = true

  deletion_protection = var.deletion_protection
  skip_final_snapshot = false

  final_snapshot_identifier = "${var.project_name}-mysql-final-${random_id.snapshot.hex}"

  enabled_cloudwatch_logs_exports = [
    "error",
    "general",
    "slowquery"
  ]

  tags = {
    Name        = "${var.project_name}-mysql"
    Project     = var.project_name
    Environment = "shared"
    ManagedBy   = "Terraform"
  }

  depends_on = [
    aws_db_subnet_group.main
  ]
}