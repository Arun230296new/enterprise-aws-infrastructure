variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "database_subnet_ids" {
  description = "Private database subnet IDs"
  type        = list(string)
}

variable "database_security_group_id" {
  description = "RDS security group ID"
  type        = string
}

variable "master_username" {
  description = "RDS master username"
  type        = string
  default     = "dbadmin"
}

variable "master_password" {
  description = "RDS master password"
  type        = string
  sensitive   = true
}

variable "instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t4g.medium"
}

variable "allocated_storage" {
  description = "Initial database storage in GB"
  type        = number
  default     = 20
}

variable "backup_retention_period" {
  description = "Automated backup retention in days"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect the database from accidental deletion"
  type        = bool
  default     = true
}
