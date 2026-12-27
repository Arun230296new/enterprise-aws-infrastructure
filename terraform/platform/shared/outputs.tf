output "vpc_id" {
  value = module.networking.vpc_id
}

output "public_subnet_ids" {
  value = module.networking.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.networking.private_subnet_ids
}

output "database_subnet_ids" {
  value = module.networking.database_subnet_ids
}

output "eks_cluster_name" {
  value = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "eks_node_group_name" {
  value = module.eks.node_group_name
}

output "ecr_repository_urls" {
  value = module.ecr.repository_urls
}

output "rds_endpoint" {
  value = module.rds.db_endpoint
}

output "database_secret_arns" {
  value = module.secrets.database_secret_arns
}

output "cloudwatch_log_group" {
  value = module.monitoring.platform_log_group_name
}

output "sns_alert_topic_arn" {
  value = module.monitoring.alert_topic_arn
}

output "external_secrets_role_arn" {
  description = "IAM role ARN for External Secrets service account"
  value       = module.iam.external_secrets_role_arn
}

output "application_log_group" {
  value = module.monitoring.application_log_group_name
}

output "audit_log_group" {
  value = module.monitoring.audit_log_group_name
}
