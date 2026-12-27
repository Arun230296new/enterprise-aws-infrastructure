output "external_secrets_role_arn" {
  description = "IRSA role ARN for External Secrets"
  value       = aws_iam_role.external_secrets.arn
}

output "external_secrets_policy_arn" {
  description = "IAM policy ARN for External Secrets"
  value       = aws_iam_policy.external_secrets.arn
}
