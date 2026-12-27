output "kms_key_arn" {
  description = "KMS encryption key ARN"
  value       = aws_kms_key.secrets.arn
}

output "kms_key_id" {
  description = "KMS encryption key ID"
  value       = aws_kms_key.secrets.key_id
}

output "database_secret_arns" {
  description = "Database secret ARNs by environment"
  value = {
    for environment, secret in aws_secretsmanager_secret.database :
    environment => secret.arn
  }
}
