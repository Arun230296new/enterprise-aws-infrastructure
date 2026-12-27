output "external_secrets_role_arn" {
  description = "IRSA role ARN for External Secrets"
  value       = aws_iam_role.irsa["external_secrets"].arn
}

output "load_balancer_controller_role_arn" {
  description = "IRSA role ARN for AWS Load Balancer Controller"
  value       = aws_iam_role.irsa["load_balancer_controller"].arn
}

output "fluent_bit_role_arn" {
  description = "IRSA role ARN for Fluent Bit"
  value       = aws_iam_role.irsa["fluent_bit"].arn
}

output "external_secrets_policy_arn" {
  value = aws_iam_policy.external_secrets.arn
}

output "load_balancer_controller_policy_arn" {
  value = aws_iam_policy.load_balancer_controller.arn
}

output "fluent_bit_policy_arn" {
  value = aws_iam_policy.fluent_bit.arn
}