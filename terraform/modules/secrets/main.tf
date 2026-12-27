resource "aws_kms_key" "secrets" {
  description             = "${var.project_name} Secrets Manager encryption key"
  deletion_window_in_days = 30
  enable_key_rotation     = true

  tags = {
    Name      = "${var.project_name}-secrets-key"
    Project   = var.project_name
    ManagedBy = "Terraform"
  }
}

resource "aws_kms_alias" "secrets" {
  name          = "alias/${var.project_name}-secrets"
  target_key_id = aws_kms_key.secrets.key_id
}

resource "aws_secretsmanager_secret" "database" {
  for_each = nonsensitive(toset(keys(var.secret_values)))

  name                    = "${var.project_name}/${each.key}/database"
  description             = "${each.key} database credentials"
  kms_key_id              = aws_kms_key.secrets.arn
  recovery_window_in_days = var.recovery_window_days

  tags = {
    Project     = var.project_name
    Environment = each.key
    ManagedBy   = "Terraform"
  }
}

resource "aws_secretsmanager_secret_version" "database" {
  for_each = nonsensitive(toset(keys(var.secret_values)))

  secret_id     = aws_secretsmanager_secret.database[each.key].id
  secret_string = var.secret_values[each.key]
}
