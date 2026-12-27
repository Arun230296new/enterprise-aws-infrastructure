variable "project_name" {
  description = "Project identifier"
  type        = string
}

variable "repository_names" {
  description = "Application ECR repositories"
  type        = list(string)
  default     = ["frontend", "backend"]
}

variable "image_retention_count" {
  description = "Number of recent images to retain"
  type        = number
  default     = 20
}
