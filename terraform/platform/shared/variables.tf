variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project_name" {
  type    = string
  default = "enterprise-three-tier"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "availability_zones" {
  type    = list(string)
  default = ["ap-southeast-2a", "ap-southeast-2b"]
}

variable "eks_cluster_version" {
  type    = string
  default = "1.34"
}

variable "eks_node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "eks_node_desired_size" {
  type    = number
  default = 3
}

variable "eks_node_min_size" {
  type    = number
  default = 2
}

variable "eks_node_max_size" {
  type    = number
  default = 4
}

variable "alert_email" {
  description = "Optional infrastructure alert email"
  type        = string
  default     = null
}

variable "cluster_public_access_cidrs" {
  description = "Public IP CIDRs allowed to access the EKS Kubernetes API"
  type        = list(string)
  default     = ["3.24.110.88/32"]
}
