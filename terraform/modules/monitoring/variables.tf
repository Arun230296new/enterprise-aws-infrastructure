variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "environment" {
  description = "Monitoring environment label"
  type        = string
  default     = "shared"
}

variable "rds_instance_identifier" {
  description = "RDS instance identifier"
  type        = string
}

variable "log_retention_days" {
  description = "Application and platform log retention in days"
  type        = number
  default     = 30
}

variable "audit_log_retention_days" {
  description = "Audit log retention in days"
  type        = number
  default     = 90
}

variable "alert_email" {
  description = "Optional email address for alert notifications"
  type        = string
  default     = null
}

variable "rds_cpu_threshold" {
  description = "RDS CPU alarm threshold percentage"
  type        = number
  default     = 80
}

variable "rds_free_storage_threshold" {
  description = "RDS free storage alarm threshold in bytes"
  type        = number
  default     = 2000000000
}

variable "rds_connections_threshold" {
  description = "RDS database connection alarm threshold"
  type        = number
  default     = 80
}
