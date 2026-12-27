output "platform_log_group_name" {
  value = aws_cloudwatch_log_group.platform.name
}

output "application_log_group_name" {
  value = aws_cloudwatch_log_group.application.name
}

output "application_log_group_arn" {
  value = aws_cloudwatch_log_group.application.arn
}

output "audit_log_group_name" {
  value = aws_cloudwatch_log_group.audit.name
}

output "alert_topic_arn" {
  value = aws_sns_topic.alerts.arn
}
output "cloudtrail_bucket_name" {
  description = "Dedicated CloudTrail S3 bucket"
  value       = aws_s3_bucket.cloudtrail.bucket
}

output "cloudtrail_trail_arn" {
  description = "Multi-region CloudTrail trail ARN"
  value       = aws_cloudtrail.audit.arn
}
