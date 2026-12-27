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

output "secrets_kms_key_arn" {
  value = module.secrets.kms_key_arn
}

output "cloudwatch_log_group" {
  value = module.monitoring.platform_log_group_name
}

output "application_log_group" {
  value = module.monitoring.application_log_group_name
}

output "application_log_group_arn" {
  value = module.monitoring.application_log_group_arn
}

output "audit_log_group" {
  value = module.monitoring.audit_log_group_name
}

output "sns_alert_topic_arn" {
  value = module.monitoring.alert_topic_arn
}

output "external_secrets_role_arn" {
  value = module.iam.external_secrets_role_arn
}

output "load_balancer_controller_role_arn" {
  value = module.iam.load_balancer_controller_role_arn
}

output "fluent_bit_role_arn" {
  value = module.iam.fluent_bit_role_arn
}
output "alb_security_group_id" {
  description = "Security group ID for the application load balancer"
  value       = module.security.alb_security_group_id
}

output "cloudtrail_bucket_name" {
  description = "Dedicated audit log bucket"
  value       = module.monitoring.cloudtrail_bucket_name
}

output "cloudtrail_trail_arn" {
  description = "Multi-region CloudTrail trail ARN"
  value       = module.monitoring.cloudtrail_trail_arn
}
