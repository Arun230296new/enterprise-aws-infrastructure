variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "secret_values" {
  description = "JSON-formatted database credentials keyed by environment"
  type        = map(string)
  sensitive   = true
}

variable "recovery_window_days" {
  description = "Secrets Manager recovery window"
  type        = number
  default     = 7
}
