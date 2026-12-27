variable "aws_region" {
  description = "AWS region for Terraform state"
  type        = string
  default     = "ap-southeast-2"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state"
  type        = string
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "enterprise-three-tier"
}
