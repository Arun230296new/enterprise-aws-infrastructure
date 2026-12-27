variable "project_name" {
  description = "Project name"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "allowed_http_cidrs" {
  description = "CIDRs allowed to access the application load balancer"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "mysql_port" {
  description = "MySQL database port"
  type        = number
  default     = 3306
}
