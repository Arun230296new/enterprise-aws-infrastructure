output "platform_log_group_name" {
  description = "CloudWatch platform log group"
  value       = aws_cloudwatch_log_group.platform.name
}

output "application_log_group_name" {
  description = "CloudWatch application log group"
  value       = aws_cloudwatch_log_group.application.name
}

output "audit_log_group_name" {
  description = "CloudWatch audit log group"
  value       = aws_cloudwatch_log_group.audit.name
}

output "alert_topic_arn" {
  description = "SNS infrastructure alert topic ARN"
  value       = aws_sns_topic.alerts.arn
}

output "rds_cpu_alarm_name" {
  description = "RDS CPU alarm name"
  value       = aws_cloudwatch_metric_alarm.rds_cpu.alarm_name
}

output "rds_storage_alarm_name" {
  description = "RDS free storage alarm name"
  value       = aws_cloudwatch_metric_alarm.rds_free_storage.alarm_name
}

output "rds_connections_alarm_name" {
  description = "RDS connections alarm name"
  value       = aws_cloudwatch_metric_alarm.rds_connections.alarm_name
}
